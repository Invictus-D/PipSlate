import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../risk/application/risk_controller.dart';
import '../../risk/domain/risk_models.dart';
import '../../trades/application/trades_controller.dart';
import '../../trades/domain/trade_models.dart';
import '../domain/analytics_engine.dart';

/// Shared global filter controller powering both Dashboard and Analytics.
class DashboardFilterNotifier extends Notifier<DashboardFilterState> {
  @override
  DashboardFilterState build() => const DashboardFilterState();

  void setTimeframe(DashboardTimeframe timeframe) {
    state = state.copyWith(timeframe: timeframe);
  }

  void setAccount(String? accountId) {
    state = state.copyWith(
      accountId: accountId,
      clearAccountId: accountId == null,
    );
  }

  void setMarket(TradeMarket? market) {
    state = state.copyWith(market: market, clearMarket: market == null);
  }

  void setTag(String? tagId) {
    state = state.copyWith(tagId: tagId, clearTagId: tagId == null);
  }

  void setSetup(String? setup) {
    state = state.copyWith(
      setup: setup,
      clearSetup: setup == null || setup.isEmpty,
    );
  }

  void resetExtras() => state = state.resetExtras();

  void resetAll() => state = const DashboardFilterState();
}

final dashboardFilterProvider =
    NotifierProvider<DashboardFilterNotifier, DashboardFilterState>(
      DashboardFilterNotifier.new,
    );

// Never combine nominal values across different account currencies.
final reportingAccountProvider = Provider<String?>((ref) {
  final selected = ref.watch(
    dashboardFilterProvider.select((f) => f.accountId),
  );
  final accounts =
      ref.watch(accountsStreamProvider).value ?? const <AccountModel>[];
  if (selected != null && accounts.any((a) => a.id == selected)) {
    return selected;
  }
  return accounts.map((a) => a.currency).toSet().length > 1
      ? accounts.first.id
      : null;
});

/// True when active accounts use more than one distinct currency.
final hasMixedCurrenciesProvider = Provider<bool>((ref) {
  final accounts =
      ref.watch(accountsStreamProvider).value ?? const <AccountModel>[];
  return accounts.map((a) => a.currency.toUpperCase()).toSet().length > 1;
});

/// Active reporting currency code (e.g. `'USD'`, `'INR'`), or `null` when
/// no account exists yet.
final activeCurrencyProvider = Provider<String?>((ref) {
  final accounts =
      ref.watch(accountsStreamProvider).value ?? const <AccountModel>[];
  if (accounts.isEmpty) return 'USD';
  final reportingId = ref.watch(reportingAccountProvider);
  if (reportingId != null) {
    final match = accounts.where((a) => a.id == reportingId);
    if (match.isNotEmpty) return match.first.currency.toUpperCase();
  }
  final distinct = accounts.map((a) => a.currency.toUpperCase()).toSet();
  return distinct.length == 1
      ? distinct.first
      : accounts.first.currency.toUpperCase();
});

final filteredExitSlicesProvider = Provider<List<TradeRecord>>((ref) {
  final trades = ref.watch(allTradesStreamProvider).value ?? const [];
  final filter = ref.watch(dashboardFilterProvider);
  ref.watch(journalDayProvider);
  final id = ref.watch(reportingAccountProvider);
  final ids =
      ref.watch(accountsStreamProvider).value?.map((a) => a.id).toSet() ??
      <String>{};
  final scoped = trades.where(
    (t) => id == null ? ids.contains(t.accountId) : t.accountId == id,
  );
  final normalized = filter.copyWith(accountId: id, clearAccountId: id == null);
  return AnalyticsEngine.filterTrades(scoped, normalized);
});

// Lists and psychology count positions, while charts replay individual days.
final filteredDashboardTradesProvider = Provider<List<TradeRecord>>((ref) {
  return AnalyticsEngine.groupPositions(ref.watch(filteredExitSlicesProvider));
});

typedef _Capital = (double, List<(DateTime, double)>);
final _analyticsCapitalProvider = Provider<_Capital>((ref) {
  ref.watch(journalDayProvider);
  final id = ref.watch(reportingAccountProvider);
  final accounts =
      ref.watch(accountsStreamProvider).value ?? const <AccountModel>[];
  final scope = accounts.where((a) => id == null || a.id == id);
  final ids = scope.map((a) => a.id).toSet();
  var opening = scope.fold<double>(0, (sum, a) => sum + a.startingBalance);
  final start = AnalyticsEngine.periodStart(ref.watch(dashboardFilterProvider));
  if (start != null) {
    final history =
        ref.watch(allTradesStreamProvider).value ?? const <TradeRecord>[];
    for (final t
        in history
            .where((t) => ids.contains(t.accountId))
            .expand((t) => t.byExitDay)) {
      if (t.exitAt?.isBefore(start) ?? false) opening += t.netPnl;
    }
  }
  final flows = <(DateTime, double)>[];
  final transfers =
      ref.watch(accountTransactionsStreamProvider).value ??
      const <AccountTransactionModel>[];
  for (final tx in transfers.where((tx) => ids.contains(tx.accountId))) {
    final amount = tx.type == AccountTransactionType.deposit
        ? tx.amount
        : -tx.amount;
    if (start != null && tx.occurredAt.isBefore(start)) {
      opening += amount;
    } else {
      flows.add((tx.occurredAt, amount));
    }
  }
  return (opening, flows);
});

// Keep small journals synchronous and isolate large calculations from gestures.
final overviewReportProvider = FutureProvider<AnalyticsReport>((ref) {
  final trades = ref.watch(filteredExitSlicesProvider);
  final capital = ref.watch(_analyticsCapitalProvider);
  if (trades.length < 250) {
    return AnalyticsEngine.buildReport(
      trades,
      startingCapital: capital.$1,
      cashFlows: capital.$2,
      includeBreakdowns: false,
    );
  }
  return _computeReport(trades, capital, includeBreakdowns: false);
});

// The closure is created outside the Riverpod callback so it cannot capture ref.
Future<AnalyticsReport> _computeReport(
  List<TradeRecord> trades,
  _Capital capital, {
  bool includeBreakdowns = true,
}) => Isolate.run(
  () => AnalyticsEngine.buildReport(
    trades,
    startingCapital: capital.$1,
    cashFlows: capital.$2,
    includeBreakdowns: includeBreakdowns,
  ),
);

final analyticsReportProvider = FutureProvider.autoDispose<AnalyticsReport>((
  ref,
) {
  final trades = ref.watch(filteredExitSlicesProvider);
  final capital = ref.watch(_analyticsCapitalProvider);
  if (trades.length < 250) {
    return AnalyticsEngine.buildReport(
      trades,
      startingCapital: capital.$1,
      cashFlows: capital.$2,
    );
  }
  return _computeReport(trades, capital);
});
