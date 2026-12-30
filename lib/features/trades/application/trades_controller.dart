import 'dart:async';
import '../../../core/seed/private_journal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/trade_repository.dart';
import '../../../core/services/screenshot_storage_service.dart';
import '../../../core/utils/trade_math.dart';
import '../domain/trade_filters.dart';
import '../domain/trade_models.dart';

// Recompute date-sensitive views even if the journal is idle across midnight.
final journalDayProvider = Provider<DateTime>((ref) {
  final now = DateTime.now();
  final next = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(next.difference(now), () => ref.invalidateSelf());
  ref.onDispose(timer.cancel);
  return now;
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final tradeRepositoryProvider = Provider<TradeRepository>((ref) {
  return DriftTradeRepository(ref.watch(appDatabaseProvider));
});

final screenshotStorageProvider = Provider<ScreenshotStorageService>((ref) {
  return ScreenshotStorageService();
});

final bootstrapProvider = FutureProvider<List<AccountItem>>((ref) async {
  final repo = ref.watch(tradeRepositoryProvider);
  if (PrivateJournal.enabled) {
    await PrivateJournal.install(
      ref.watch(appDatabaseProvider),
      PrivateJournal.payload,
    );
  }
  await repo.ensureSeeded();
  return repo.loadAccounts();
});

/// `null` means "All Accounts".
class ActiveAccountNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? accountId) => state = accountId;
}

final activeAccountIdProvider =
    NotifierProvider<ActiveAccountNotifier, String?>(ActiveAccountNotifier.new);

/// Reactive stream of trades scoped to the active account selector.
final tradesStreamProvider = StreamProvider<List<TradeRecord>>((ref) async* {
  await ref.watch(bootstrapProvider.future);
  final repo = ref.watch(tradeRepositoryProvider);
  final accountId = ref.watch(activeAccountIdProvider);
  yield* repo.watchTrades(accountId: accountId);
});

/// Unfiltered stream across all accounts for the Trades search/filter tab.
final allTradesStreamProvider = StreamProvider<List<TradeRecord>>((ref) async* {
  await ref.watch(bootstrapProvider.future);
  final repo = ref.watch(tradeRepositoryProvider);
  yield* repo.watchTrades();
});

/// Phase 2 search, filter & sort controller for the Trades screen.
class TradeFilterNotifier extends Notifier<TradeFilterState> {
  @override
  TradeFilterState build() => const TradeFilterState();

  void setQuery(String value) => state = state.copyWith(query: value);

  void setDateRange(DateTime? start, DateTime? end) {
    state = state.copyWith(
      startDate: start,
      clearStartDate: start == null,
      endDate: end,
      clearEndDate: end == null,
    );
  }

  void toggleMarket(TradeMarket market) {
    final next = {...state.markets};
    if (!next.add(market)) next.remove(market);
    state = state.copyWith(markets: next);
  }

  void setDirection(TradeDirection? direction) {
    state = state.copyWith(
      direction: direction,
      clearDirection: direction == null,
    );
  }

  void setOutcome(TradeOutcomeFilter outcome) {
    state = state.copyWith(outcome: outcome);
  }

  void setStatus(TradeStatus? status) {
    state = state.copyWith(status: status, clearStatus: status == null);
  }

  void setSetup(String? setup) {
    state = state.copyWith(
      setup: setup,
      clearSetup: setup == null || setup.isEmpty,
    );
  }

  void toggleTag(String tagId) {
    final next = {...state.tagIds};
    if (!next.add(tagId)) next.remove(tagId);
    state = state.copyWith(tagIds: next);
  }

  void setAccount(String? accountId) {
    state = state.copyWith(
      accountId: accountId,
      clearAccountId: accountId == null,
    );
  }

  void setSort(TradeSortBy sortBy) => state = state.copyWith(sortBy: sortBy);

  void reset() => state = state.reset();
}

final tradeFilterProvider =
    NotifierProvider<TradeFilterNotifier, TradeFilterState>(
      TradeFilterNotifier.new,
    );

final filteredTradesProvider = Provider<List<TradeRecord>>((ref) {
  final allTrades = ref.watch(allTradesStreamProvider).value ?? const [];
  final filter = ref.watch(tradeFilterProvider);
  final activeAccountId = ref.watch(activeAccountIdProvider);
  final effectiveFilter = filter.accountId == null && activeAccountId != null
      ? filter.copyWith(accountId: activeAccountId)
      : filter;
  return TradeFilterEngine.apply(
    allTrades,
    effectiveFilter,
    alreadyNewestFirst: true,
  );
});

final availableSetupsProvider = Provider<List<String>>((ref) {
  final allTrades = ref.watch(allTradesStreamProvider).value ?? const [];
  return TradeFilterEngine.uniqueSetups(allTrades);
});

/// One index per history revision, rather than one linear scan per detail page.
final tradesByIdProvider = Provider<Map<String, TradeRecord>>((ref) {
  final trades = ref.watch(allTradesStreamProvider).value ?? const [];
  return {for (final trade in trades) trade.id: trade};
});

final tradeByIdProvider = Provider.autoDispose.family<TradeRecord?, String>(
  (ref, id) => ref.watch(tradesByIdProvider.select((index) => index[id])),
);

/// Aggregated metrics across closed / partially exited trades.
final dashboardMetricsProvider = Provider<PerformanceMetrics>((ref) {
  final trades = ref.watch(tradesStreamProvider).value ?? const [];
  final ordered = trades.toList()
    ..sort((a, b) => (a.exitAt ?? a.entryAt).compareTo(b.exitAt ?? b.entryAt));
  final summaries = <ClosedTradeSummary>[];
  for (final t in ordered) {
    final s = t.toClosedSummary();
    if (s != null) summaries.add(s);
  }
  return TradeMath.summarize(summaries);
});

/// Chronological cumulative Net P&L equity curve starting at 0.
final dashboardEquitySeriesProvider = Provider<List<double>>((ref) {
  final trades = ref.watch(tradesStreamProvider).value ?? const [];
  final realized =
      trades
          .where((t) => t.status == TradeStatus.closed || t.totalExitQty > 0)
          .toList()
        ..sort(
          (a, b) => (a.exitAt ?? a.entryAt).compareTo(b.exitAt ?? b.entryAt),
        );

  final points = <double>[0];
  var running = 0.0;
  for (final t in realized) {
    running += t.netPnl;
    points.add(running);
  }
  return points;
});

/// Controller for CRUD actions, duplication, soft-delete + undo, and partial exits.
class TradesActions {
  TradesActions(this._repo);

  final TradeRepository _repo;
  final _uuid = const Uuid();

  Future<void> save(TradeRecord trade) => _repo.saveTrade(trade);

  Future<void> delete(String tradeId) => _repo.softDeleteTrade(tradeId);

  Future<void> restore(String tradeId) => _repo.restoreTrade(tradeId);

  Future<TradeRecord> duplicate(TradeRecord source) async {
    final now = DateTime.now();
    final newId = _uuid.v4();
    final copy = source.copyWith(
      id: newId,
      symbol: source.symbol,
      entryAt: now,
      exitAt: source.status == TradeStatus.closed ? now : null,
      clearExitAt: source.status == TradeStatus.open,
      executions: source.executions
          .map(
            (e) => e.copyWith(id: _uuid.v4(), tradeId: newId, executedAt: now),
          )
          .toList(),
      attachments: source.attachments
          .map(
            (a) => a.copyWith(id: _uuid.v4(), tradeId: newId, createdAt: now),
          )
          .toList(),
      tags: [...source.tags],
      playbookId: source.playbookId,
      preMood: source.preMood,
      postMood: source.postMood,
      disciplineScore: source.disciplineScore,
      mistakes: [...source.mistakes],
      checklistItems: source.checklistItems
          .map((c) => c.copyWith(id: _uuid.v4(), tradeId: newId))
          .toList(),
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveTrade(copy);
    return copy;
  }

  /// Appends a partial (or full closing) exit execution leg to an existing trade.
  /// If the trade had no explicit execution legs yet, converts its initial entry
  /// into leg #1 so weighted averages and realized P&L stay exact.
  Future<TradeRecord> addExitLeg({
    required TradeRecord trade,
    required double price,
    required double quantity,
    required DateTime executedAt,
    double charges = 0,
    String? note,
  }) async {
    final now = DateTime.now();
    if (!price.isFinite ||
        !quantity.isFinite ||
        !charges.isFinite ||
        price <= 0 ||
        quantity <= 0 ||
        charges < 0 ||
        quantity > trade.remainingQty + trade.totalEntryQty * 1e-12 ||
        executedAt.isBefore(trade.entryAt)) {
      throw ArgumentError('Invalid exit price, quantity, time or fee.');
    }
    final legs = [...trade.executions];

    if (legs.where((l) => l.legType == ExecutionLegType.entry).isEmpty) {
      legs.add(
        TradeExecutionModel(
          id: _uuid.v4(),
          tradeId: trade.id,
          legType: ExecutionLegType.entry,
          price: trade.entryPrice,
          quantity: trade.quantity,
          executedAt: trade.entryAt,
          note: 'Initial entry',
        ),
      );
    }

    legs.add(
      TradeExecutionModel(
        id: _uuid.v4(),
        tradeId: trade.id,
        legType: ExecutionLegType.exit,
        price: price,
        quantity: quantity,
        charges: charges,
        executedAt: executedAt,
        note: note,
      ),
    );

    final draft = trade.copyWith(executions: legs, updatedAt: now);
    final isNowClosed = draft.remainingQty <= 0;
    final updated = draft.copyWith(
      status: isNowClosed ? TradeStatus.closed : TradeStatus.open,
      exitAt: executedAt,
      exitPrice: draft.avgExitPrice,
    );
    await _repo.saveTrade(updated);
    return updated;
  }
}

final tradesActionsProvider = Provider<TradesActions>((ref) {
  return TradesActions(ref.watch(tradeRepositoryProvider));
});
