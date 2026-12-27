import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/seed/demo_seed_data.dart';
import 'package:trading_journal/core/utils/formatters.dart';
import 'package:trading_journal/core/utils/trade_math.dart';

void main() {
  group('TradeMath', () {
    test('calculates long and short gross P&L', () {
      expect(
        TradeMath.calculateGrossPnl(
          direction: TradeDirection.long,
          entryPrice: 100,
          exitPrice: 125,
          quantity: 10,
        ),
        250,
      );
      expect(
        TradeMath.calculateGrossPnl(
          direction: TradeDirection.short,
          entryPrice: 200,
          exitPrice: 170,
          quantity: 5,
        ),
        150,
      );
    });

    test('calculates net P&L after charges breakdown', () {
      const charges = TradeCharges(
        brokerage: 40,
        stt: 32,
        gst: 7.2,
        otherCharges: 10.8,
        slippage: 10,
      );
      expect(charges.total, 100);
      expect(TradeMath.calculateNetPnl(grossPnl: 1200, charges: charges), 1100);
    });

    test('computes weighted average price for scaling legs', () {
      final avg = TradeMath.weightedAveragePrice(const [
        ExecutionLeg(price: 100, quantity: 10),
        ExecutionLeg(price: 120, quantity: 30),
      ]);
      expect(avg, 115);
    });

    test('computes R-multiple accurately and returns null without SL', () {
      final r = TradeMath.calculateRMultiple(
        direction: TradeDirection.long,
        entryPrice: 100,
        stopLoss: 90,
        quantity: 10,
        netPnl: 250,
      );
      expect(r, closeTo(2.5, 1e-9));

      expect(
        TradeMath.calculateRMultiple(
          direction: TradeDirection.long,
          entryPrice: 100,
          stopLoss: null,
          quantity: 10,
          netPnl: 250,
        ),
        isNull,
      );
    });

    test('computes position size from risk percent', () {
      final qty = TradeMath.calculatePositionSize(
        accountBalance: 100000,
        riskPct: 1.0,
        entryPrice: 500,
        stopLoss: 480,
      );
      expect(qty, 50);
    });

    test('summarizes KPIs and max drawdown accurately', () {
      final metrics = TradeMath.summarize(const [
        ClosedTradeSummary(grossPnl: 1000, charges: 0, rMultiple: 2.0),
        ClosedTradeSummary(grossPnl: -400, charges: 0, rMultiple: -1.0),
        ClosedTradeSummary(grossPnl: -200, charges: 0, rMultiple: -0.5),
        ClosedTradeSummary(grossPnl: 800, charges: 0, rMultiple: 1.5),
      ]);

      expect(metrics.tradeCount, 4);
      expect(metrics.winCount, 2);
      expect(metrics.lossCount, 2);
      expect(metrics.netPnl, 1200);
      expect(metrics.winRatePct, 50);
      expect(metrics.profitFactor, closeTo(3.0, 1e-9));
      expect(metrics.expectancy, 300);
      expect(metrics.avgWin, 900);
      expect(metrics.avgLoss, 300);
      expect(metrics.avgRMultiple, closeTo(0.5, 1e-9));
      expect(metrics.maxDrawdown, 600);
    });

    test('demo seed data produces consistent equity curve and metrics', () {
      final m = DemoSeedData.metrics();
      final eq = DemoSeedData.equitySeries();
      expect(m.tradeCount, DemoSeedData.trades.length);
      expect(eq.length, DemoSeedData.trades.length + 1);
      expect(eq.last, closeTo(m.netPnl, 1e-9));
    });
  });

  group('AppFormatters', () {
    test('formats INR with Indian grouping and sign', () {
      expect(AppFormatters.inr(48250, showSign: true), '+₹48,250');
      expect(AppFormatters.inr(-123456), '-₹1,23,456');
      expect(AppFormatters.inr(0), '₹0');
      expect(AppFormatters.inr(-0.4), '₹0');
      expect(AppFormatters.rMultiple(2.4), '+2.4R');
      expect(AppFormatters.rMultiple(-1.0), '-1.0R');
      expect(AppFormatters.rMultiple(-0.04), '0.0R');
      expect(AppFormatters.pct(-0.01, showSign: true), '0.0%');
    });
  });
}
