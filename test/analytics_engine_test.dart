import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/features/analytics/domain/analytics_engine.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

void main() {
  const tagA = TagModel(id: 'tag-a', name: 'A+ Setup', colorHex: '#10B981');

  final trades = <TradeRecord>[
    TradeRecord(
      id: 't1',
      accountId: 'fno',
      symbol: 'NIFTY',
      market: TradeMarket.fno,
      direction: TradeDirection.long,
      status: TradeStatus.closed,
      entryPrice: 100,
      exitPrice: 150,
      quantity: 20,
      stopLoss: 80, // risk 400 -> gross 1000, charges 0 -> +2.5R
      entryAt: DateTime(2026, 12, 21, 9, 30), // Monday
      exitAt: DateTime(2026, 12, 21, 9, 50), // Scalp (<30m)
      setup: 'ORB Breakout',
      tags: const [tagA],
      createdAt: DateTime(2026, 12, 21),
      updatedAt: DateTime(2026, 12, 21),
    ),
    TradeRecord(
      id: 't2',
      accountId: 'fno',
      symbol: 'BANKNIFTY',
      market: TradeMarket.fno,
      direction: TradeDirection.short,
      status: TradeStatus.closed,
      entryPrice: 200,
      exitPrice: 240,
      quantity: 10,
      stopLoss: 240, // risk 400 -> gross -400 -> -1.0R
      entryAt: DateTime(2026, 12, 22, 11, 0), // Tuesday
      exitAt: DateTime(2026, 12, 22, 13, 0), // Intraday (2h)
      setup: 'ORB Breakout',
      createdAt: DateTime(2026, 12, 22),
      updatedAt: DateTime(2026, 12, 22),
    ),
    TradeRecord(
      id: 't3',
      accountId: 'eq',
      symbol: 'RELIANCE',
      market: TradeMarket.equity,
      direction: TradeDirection.long,
      status: TradeStatus.closed,
      entryPrice: 1000,
      exitPrice: 980,
      quantity: 10,
      stopLoss: 960, // risk 400 -> gross -200 -> -0.5R
      entryAt: DateTime(2026, 12, 23, 14, 0), // Wednesday
      exitAt: DateTime(2026, 12, 27, 10, 0), // Swing (3d+)
      setup: 'Pullback',
      createdAt: DateTime(2026, 12, 23),
      updatedAt: DateTime(2026, 12, 23),
    ),
    TradeRecord(
      id: 't4',
      accountId: 'eq',
      symbol: 'TCS',
      market: TradeMarket.equity,
      direction: TradeDirection.long,
      status: TradeStatus.open,
      entryPrice: 4000,
      quantity: 5,
      entryAt: DateTime(2026, 12, 27, 10, 0),
      createdAt: DateTime(2026, 12, 27),
      updatedAt: DateTime(2026, 12, 27),
    ),
  ];

  group('AnalyticsEngine (Phase 3)', () {
    test('computes KPIs, drawdown %, recovery %, and largest win/loss', () {
      final report = AnalyticsEngine.buildReport(
        trades,
        startingCapital: 10000,
      );

      expect(report.tradeCount, 3);
      expect(report.openCount, 1);
      expect(report.winCount, 1);
      expect(report.lossCount, 2);
      expect(report.grossPnl, 400);
      expect(report.netPnl, 400);
      expect(report.largestWin, 1000);
      expect(report.largestLoss, -400);
      expect(report.avgWin, 1000);
      expect(report.avgLoss, 300);
      expect(report.maxDrawdown, 600);
      expect(report.maxDrawdownPct, closeTo(600 / 11000 * 100, 1e-6));
      expect(report.currentDrawdown, 600);
      expect(report.isInDrawdown, isTrue);
      expect(report.recoveryNeededPct, closeTo(600 / 10400 * 100, 1e-6));
      expect(report.equityCurve.length, 4);
    });

    test('buckets R-multiples accurately', () {
      final report = AnalyticsEngine.buildReport(trades);
      final counts = report.rDistribution.map((b) => b.count).toList();
      // <-1R:0, -1..0R:2 (-1.0, -0.5), 0..1R:0, 1..2R:0, 2..3R:1 (+2.5), 3R+:0
      expect(counts, [0, 2, 0, 0, 1, 0]);
    });

    test(
      'builds weekday, holding time, setup, market, and side breakdowns',
      () {
        final report = AnalyticsEngine.buildReport(trades);

        expect(report.byWeekday.map((r) => r.label), ['Mon', 'Tue', 'Wed']);
        expect(report.byHoldingTime.map((r) => r.label), [
          'Scalp (<30m)',
          'Intraday (30m–6h)',
          'Swing (3d+)',
        ]);
        expect(report.bySetup.first.label, 'ORB Breakout');
        expect(report.bySetup.first.netPnl, 600);
        expect(report.byMarket.first.label, 'F&O');
        expect(report.byDirection.first.label, 'Long');
        expect(report.byHour.length, 3);
      },
    );

    test('filters globally by timeframe, market, setup, and tag', () {
      final now = DateTime(2026, 12, 27, 15, 0);
      final filtered = AnalyticsEngine.filterTrades(
        trades,
        const DashboardFilterState(
          timeframe: DashboardTimeframe.d7,
          market: TradeMarket.fno,
          tagId: 'tag-a',
        ),
        now: now,
      );
      expect(filtered.map((t) => t.id), ['t1']);
    });
  });
}
