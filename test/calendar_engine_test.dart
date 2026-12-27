import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/features/calendar/domain/calendar_models.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

void main() {
  final trades = <TradeRecord>[
    TradeRecord(
      id: 't1',
      accountId: 'fno',
      symbol: 'NIFTY',
      market: TradeMarket.fno,
      direction: TradeDirection.long,
      status: TradeStatus.closed,
      entryPrice: 100,
      exitPrice: 160,
      quantity: 100, // +6000
      entryAt: DateTime(2026, 12, 21, 10, 0),
      exitAt: DateTime(2026, 12, 21, 12, 0),
      setup: 'ORB Breakout',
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
      exitPrice: 260,
      quantity: 50, // -3000
      entryAt: DateTime(2026, 12, 22, 10, 0),
      exitAt: DateTime(2026, 12, 22, 12, 0),
      setup: 'Range Fade',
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
      exitPrice: 1030,
      quantity: 50, // +1500
      entryAt: DateTime(2026, 12, 22, 14, 0),
      exitAt: DateTime(2026, 12, 22, 15, 0),
      setup: 'ORB Breakout',
      createdAt: DateTime(2026, 12, 22),
      updatedAt: DateTime(2026, 12, 22),
    ),
  ];

  final reviews = <DailyReviewModel>[
    DailyReviewModel(
      id: 'r1',
      reviewType: ReviewType.daily,
      reviewDate: '2026-12-21',
      wentWell: 'Stuck to plan',
      createdAt: DateTime(2026, 12, 21),
      updatedAt: DateTime(2026, 12, 21),
    ),
    DailyReviewModel(
      id: 'w1',
      reviewType: ReviewType.weekly,
      reviewDate: '2026-12-21',
      nextFocus: '- Cut losers fast\n* Max 2 trades/day',
      createdAt: DateTime(2026, 12, 27),
      updatedAt: DateTime(2026, 12, 27),
    ),
  ];

  group('CalendarEngine (Phase 4)', () {
    test(
      'builds month heatmap grid with intensity scaling and weekly totals',
      () {
        final summary = CalendarEngine.buildMonthGrid(
          year: 2026,
          month: 12,
          trades: trades,
          reviews: reviews,
        );

        expect(summary.netPnl, 4500);
        expect(summary.greenDays, 1); // Dec 21: +6000
        expect(summary.redDays, 1); // Dec 22: -3000 + 1500 = -1500
        expect(summary.activeDays, 2);
        expect(summary.totalTrades, 3);

        final targetWeek = summary.weeks.firstWhere(
          (w) => w.weekKey == '2026-12-21',
        );
        expect(targetWeek.weeklyPnl, 4500);
        expect(targetWeek.weeklyTradeCount, 3);
        expect(targetWeek.hasWeeklyReview, isTrue);

        final dec21 = targetWeek.days[0];
        final dec22 = targetWeek.days[1];
        expect(dec21.netPnl, 6000);
        expect(dec21.intensity, closeTo(1.0, 1e-9));
        expect(dec21.hasReview, isTrue);
        expect(dec22.netPnl, -1500);
        expect(dec22.intensity, closeTo(0.25, 1e-9));
      },
    );

    test('computes weekly auto-summary and carry-forward checklist items', () {
      final wk = CalendarEngine.buildWeeklySummary(
        weekStartDate: DateTime(2026, 12, 23), // Wednesday -> Monday Dec 21
        trades: trades,
      );
      expect(CalendarEngine.dateKey(wk.weekStart), '2026-12-21');
      expect(wk.netPnl, 4500);
      expect(wk.tradeCount, 3);
      expect(wk.winCount, 2);
      expect(wk.lossCount, 1);
      expect(wk.topSetup, 'ORB Breakout');
      expect(wk.topSetupPnl, 7500);
      expect(wk.worstSymbol, 'BANKNIFTY');
      expect(wk.worstSymbolPnl, -3000);
      expect(wk.bestDayPnl, 6000);
      expect(wk.worstDayPnl, -1500);

      expect(reviews.last.focusChecklistItems, [
        'Cut losers fast',
        'Max 2 trades/day',
      ]);
    });

    test('formats compact P&L labels for tight calendar cells', () {
      expect(CalendarEngine.compactPnl(6400), '+6.4k');
      expect(CalendarEngine.compactPnl(-12500), '-13k');
      expect(CalendarEngine.compactPnl(150000), '+1.5L');
      expect(CalendarEngine.compactPnl(-450), '-450');
    });
  });
}
