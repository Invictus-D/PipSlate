import 'dart:async';
import 'dart:isolate';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/database/app_database.dart';
import 'package:trading_journal/core/database/trade_repository.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/features/analytics/application/analytics_controller.dart';
import 'package:trading_journal/features/risk/application/risk_controller.dart';
import 'package:trading_journal/features/analytics/domain/analytics_engine.dart';
import 'package:trading_journal/features/calendar/domain/calendar_models.dart';
import 'package:trading_journal/features/trades/domain/trade_filters.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

final _now = DateTime(2026, 1, 2, 12);

TradeRecord _trade(int index) {
  final at = _now.subtract(Duration(hours: index));
  return TradeRecord(
    id: 'perf-$index',
    accountId: DriftTradeRepository.defaultFnoAccountId,
    symbol: index.isEven ? 'XAUUSD' : 'EURUSD',
    market: TradeMarket.cfd,
    direction: TradeDirection.long,
    status: TradeStatus.closed,
    entryPrice: 100,
    exitPrice: index.isEven ? 102 : 99,
    quantity: 2,
    stopLoss: 98,
    entryAt: at,
    exitAt: at.add(const Duration(minutes: 10)),
    brokerage: .25,
    notes: 'Performance test',
    createdAt: at,
    updatedAt: at,
  );
}

Future<AnalyticsReport> _backgroundReport(List<TradeRecord> trades) =>
    Isolate.run(() => AnalyticsEngine.buildReport(trades, startingCapital: 5000));

void main() {
  test('Immutable snapshots cache derived values without stale edited legs', () {
    final fills = [
      TradeExecutionModel(id: 'in', tradeId: 'perf-0', legType: ExecutionLegType.entry,
          price: 100, quantity: 2, executedAt: _now),
      TradeExecutionModel(id: 'out', tradeId: 'perf-0', legType: ExecutionLegType.exit,
          price: 103, quantity: 1, charges: .5, executedAt: _now),
    ];
    final t = _trade(0).copyWith(executions: fills, status: TradeStatus.open);
    expect(t.netPnl, 2.25);
    fills.add(TradeExecutionModel(id: 'out2', tradeId: t.id,
        legType: ExecutionLegType.exit, price: 105, quantity: 1,
        executedAt: _now.add(const Duration(days: 1))));
    expect(t.totalExitQty, 1);
    expect(t.netPnl, 2.25);
    expect(identical(t.byExitDay, t.byExitDay), isTrue);
    final edited = t.copyWith(executions: fills);
    expect(edited.totalExitQty, 2);
    expect(edited.netPnl, 7.25);
    expect(edited.byExitDay.fold<double>(0, (sum, slice) => sum + slice.netPnl),
        closeTo(edited.netPnl, 1e-9));
    expect(() => t.executions.clear(), throwsUnsupportedError);
  });

  for (final size in [500, 5000, 10000]) {
    test('History of $size trades keeps overview, breakdowns and search accurate', () async {
      final trades = List.generate(size, _trade);
      final watch = Stopwatch()..start();
      final overview = AnalyticsEngine.buildReport(
        trades, startingCapital: 5000, includeBreakdowns: false);
      final overviewUs = watch.elapsedMicroseconds;
      final full = await _backgroundReport(trades);
      expect(overview.tradeCount, size);
      expect(overview.netPnl, closeTo(size * .75, 1e-8));
      expect(overview.netPnl, full.netPnl);
      expect(overview.maxDrawdown, full.maxDrawdown);
      expect(overview.maxDrawdownPct, full.maxDrawdownPct);
      expect(overview.avgRMultiple, full.avgRMultiple);
      expect(overview.equityCurve.length, size + 1);
      expect(full.bySymbol.length, 2);
      expect(overview.bySymbol, isEmpty);
      expect(identical(full.chartPoints, full.chartPoints), isTrue);
      expect(full.chartPoints.length, lessThanOrEqualTo(240));
      expect(full.chartPoints.last.cumulativePnl, full.equityCurve.last.cumulativePnl);
      final filtered = TradeFilterEngine.apply(trades,
          const TradeFilterState(query: 'xauusd'), alreadyNewestFirst: true);
      expect(filtered, hasLength(size ~/ 2));
      expect(filtered.first.id, 'perf-0');
      expect(TradeFilterEngine.apply(trades.reversed.toList(),
          const TradeFilterState(), alreadyNewestFirst: true).first.id, 'perf-0');
      final calendar = CalendarEngine.buildMonthGrid(
        year: 2026, month: 1, trades: trades, reviews: const []);
      expect(calendar.weeks, isNotEmpty);
      // Report timings, not machine-dependent pass/fail thresholds.
      // ignore: avoid_print
      print('perf rows=$size overview_us=$overviewUs total_us=${watch.elapsedMicroseconds}');
    }, timeout: const Timeout(Duration(seconds: 60)));
  }

  test('Cold history hydration spans batches without losing trades', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftTradeRepository(db);
    await repo.ensureSeeded();
    await repo.saveAll(List.generate(501, _trade));
    final history = await repo.watchTrades().first;
    expect(history, hasLength(501));
    expect(history.first.id, 'perf-0');
    expect(history.last.id, 'perf-500');
    expect(history.fold<double>(0, (total, trade) => total + trade.netPnl),
        closeTo(501 * .75 + 3, 1e-8));
  }, timeout: const Timeout(Duration(seconds: 120)));

  test('Large overview matches full analytics after worker transfer', () async {
    final trades = List.generate(501, _trade);
    final container = ProviderContainer(overrides: [
      filteredExitSlicesProvider.overrideWithValue(trades),
      accountTransactionsStreamProvider.overrideWith((ref) => Stream.value(const [])),
      accountsStreamProvider.overrideWith((ref) => Stream.value(const [])),
    ]);
    addTearDown(container.dispose);
    // A standalone container has no mounted Consumer to keep streams active.
    final accounts = container.listen(accountsStreamProvider, (_, _) {});
    addTearDown(accounts.close);
    await container.read(accountsStreamProvider.future);
    final overview = container.listen(overviewReportProvider, (_, _) {});
    addTearDown(overview.close);
    final report = await container.read(overviewReportProvider.future);
    final full = AnalyticsEngine.buildReport(trades);
    expect(report.netPnl, full.netPnl);
    expect(report.tradeCount, 501);
    expect(report.maxDrawdown, full.maxDrawdown);
    expect(report.chartPoints.last.cumulativePnl, full.chartPoints.last.cumulativePnl);
    expect(report.bySymbol, isEmpty);
  });

  test('Same-second page cursor handles late edits, deletion and undo', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftTradeRepository(db);
    await repo.ensureSeeded();
    await repo.saveAll(List.generate(502, (i) => _trade(i).copyWith(
      entryAt: _now, exitAt: _now.add(const Duration(minutes: 10)),
    )));
    final iterator = StreamIterator(repo.watchTrades(
      accountId: DriftTradeRepository.defaultFnoAccountId,
    ));
    addTearDown(iterator.cancel);
    expect(await iterator.moveNext(), isTrue);
    final first = iterator.current;
    expect(first.map((t) => t.id).toSet(), hasLength(502));
    final last = first.last;
    await repo.saveTrade(last.copyWith(notes: 'edited'));
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current.singleWhere((t) => t.id == last.id).notes, 'edited');
    expect(identical(first.first, iterator.current.first), isTrue);
    await repo.softDeleteTrade(last.id);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, hasLength(501));
    await repo.restoreTrade(last.id);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current.map((t) => t.id).toSet(), first.map((t) => t.id).toSet());
  }, timeout: const Timeout(Duration(seconds: 120)));
}
