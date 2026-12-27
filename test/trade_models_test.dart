import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/utils/formatters.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

void main() {
  final now = DateTime(2026, 12, 27, 10, 30);

  group('TradeRecord (Phase 1 domain)', () {
    test('computes charges, net P&L, return %, R-multiple, and Hit Target', () {
      final trade = TradeRecord(
        id: 't1',
        accountId: 'acc-1',
        symbol: 'NIFTY 24500 CE',
        market: TradeMarket.fno,
        direction: TradeDirection.long,
        status: TradeStatus.closed,
        entryPrice: 140,
        exitPrice: 185,
        quantity: 150,
        lotSize: 75,
        stopLoss: 120,
        takeProfit: 180,
        entryAt: now,
        exitAt: now.add(const Duration(hours: 2)),
        brokerage: 40,
        stt: 90,
        gst: 10,
        otherCharges: 35,
        slippage: 25,
        createdAt: now,
        updatedAt: now,
      );

      expect(trade.totalCharges, 200);
      expect(trade.grossPnl, 6750);
      expect(trade.netPnl, 6550);
      expect(trade.plannedRisk, 3000);
      expect(trade.plannedReward, 6000);
      expect(trade.plannedRr, closeTo(2.0, 1e-9));
      expect(trade.rMultiple, closeTo(6550 / 3000, 1e-9));
      expect(trade.targetOutcomeLabel, 'Hit Target');
      expect(trade.quantitySummary, '2 Lots (150)');
    });

    test('computes weighted averages and partial exit remaining qty', () {
      final trade = TradeRecord(
        id: 't2',
        accountId: 'acc-1',
        symbol: 'RELIANCE',
        market: TradeMarket.equity,
        direction: TradeDirection.long,
        status: TradeStatus.open,
        entryPrice: 1200,
        quantity: 100,
        stopLoss: 1180,
        entryAt: now,
        brokerage: 20,
        executions: [
          TradeExecutionModel(
            id: 'e1',
            tradeId: 't2',
            legType: ExecutionLegType.entry,
            price: 1200,
            quantity: 60,
            executedAt: now,
          ),
          TradeExecutionModel(
            id: 'e2',
            tradeId: 't2',
            legType: ExecutionLegType.entry,
            price: 1250,
            quantity: 40,
            executedAt: now.add(const Duration(minutes: 15)),
          ),
          TradeExecutionModel(
            id: 'x1',
            tradeId: 't2',
            legType: ExecutionLegType.exit,
            price: 1270,
            quantity: 50,
            charges: 30,
            executedAt: now.add(const Duration(hours: 1)),
          ),
        ],
        createdAt: now,
        updatedAt: now,
      );

      expect(trade.avgEntryPrice, closeTo(1220, 1e-9));
      expect(trade.avgExitPrice, closeTo(1270, 1e-9));
      expect(trade.totalEntryQty, 100);
      expect(trade.totalExitQty, 50);
      expect(trade.remainingQty, 50);
      expect(trade.totalCharges, 50); // 20 base + 30 leg fee
      expect(trade.grossPnl, closeTo(2500, 1e-9));
      expect(trade.netPnl, closeTo(2450, 1e-9));
      expect(trade.targetOutcomeLabel, 'Partial Exit');
    });

    test('detects Hit Stop Loss for short trades accurately', () {
      final trade = TradeRecord(
        id: 't3',
        accountId: 'acc-1',
        symbol: 'BANKNIFTY 52200 PE',
        market: TradeMarket.fno,
        direction: TradeDirection.short,
        status: TradeStatus.closed,
        entryPrice: 200,
        exitPrice: 260,
        quantity: 30,
        stopLoss: 250,
        takeProfit: 120,
        entryAt: now,
        exitAt: now.add(const Duration(minutes: 45)),
        createdAt: now,
        updatedAt: now,
      );

      expect(trade.grossPnl, -1800);
      expect(trade.targetOutcomeLabel, 'Hit Stop Loss');
      expect(trade.rMultiple, closeTo(-1.2, 1e-9));
    });

    test('formats dates and prices cleanly', () {
      expect(AppFormatters.shortDate(now), '27 Dec');
      expect(AppFormatters.dateTime(now), '27 Dec • 10:30 AM');
      expect(AppFormatters.price(1240), '1240');
      expect(AppFormatters.price(1240.5), '1240.50');
    });
  });
}
