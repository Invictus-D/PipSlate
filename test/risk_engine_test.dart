import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/features/risk/domain/risk_models.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

AccountModel _account({
  String id = 'acc-1',
  String name = 'F&O Main',
  double startingBalance = 100000,
  double? dailyLossLimit,
  double? dailyLossLimitPct,
  int? maxTradesPerDay,
  double defaultRiskPct = 1.0,
}) {
  final now = DateTime(2026, 12, 27);
  return AccountModel(
    id: id,
    name: name,
    marketType: 'fno',
    startingBalance: startingBalance,
    dailyLossLimit: dailyLossLimit,
    dailyLossLimitPct: dailyLossLimitPct,
    maxTradesPerDay: maxTradesPerDay,
    defaultRiskPct: defaultRiskPct,
    createdAt: now,
    updatedAt: now,
  );
}

TradeRecord _trade({
  required String id,
  required String accountId,
  required double entry,
  required double exit,
  required double qty,
  required DateTime at,
  TradeStatus status = TradeStatus.closed,
}) {
  return TradeRecord(
    id: id,
    accountId: accountId,
    symbol: 'NIFTY',
    market: TradeMarket.fno,
    direction: TradeDirection.long,
    status: status,
    entryPrice: entry,
    exitPrice: status == TradeStatus.closed ? exit : null,
    quantity: qty,
    entryAt: at.subtract(const Duration(hours: 1)),
    exitAt: status == TradeStatus.closed ? at : null,
    createdAt: at,
    updatedAt: at,
  );
}

void main() {
  group('RiskEngine', () {
    test(
      'calculatePositionSize computes long size, targets, and lot rounding',
      () {
        final res = RiskEngine.calculatePositionSize(
          const PositionSizeInput(
            accountBalance: 300000,
            riskPct: 1.0, // ₹3,000
            entryPrice: 200,
            stopLoss: 185, // ₹15 risk/unit -> raw qty 200 -> 2 lots of 75 = 150
            lotSize: 75,
          ),
        );

        expect(res.isValid, isTrue);
        expect(res.direction, TradeDirection.long);
        expect(res.lots, 2);
        expect(res.quantity, 150);
        expect(res.riskAmount, closeTo(2250, 0.01));
        expect(res.positionValue, closeTo(30000, 0.01));
        expect(res.target1R, closeTo(215, 0.01));
        expect(res.target2R, closeTo(230, 0.01));
        expect(res.target3R, closeTo(245, 0.01));
        expect(res.projected2R, closeTo(4500, 0.01));
      },
    );

    test(
      'calculatePositionSize handles short trades and validation errors',
      () {
        final shortRes = RiskEngine.calculatePositionSize(
          const PositionSizeInput(
            accountBalance: 100000,
            riskPct: 2.0, // ₹2,000
            entryPrice: 500,
            stopLoss: 520, // ₹20/unit -> 100 qty
          ),
        );
        expect(shortRes.isValid, isTrue);
        expect(shortRes.direction, TradeDirection.short);
        expect(shortRes.quantity, 100);
        expect(shortRes.target2R, closeTo(460, 0.01));

        final bad = RiskEngine.calculatePositionSize(
          const PositionSizeInput(
            accountBalance: 100000,
            riskPct: 1.0,
            entryPrice: 100,
            stopLoss: 100,
          ),
        );
        expect(bad.isValid, isFalse);
      },
    );

    test('computeAccountSummary & combined equity track transfers and P&L', () {
      final today = DateTime(2026, 12, 27, 15, 0);
      final yesterday = DateTime(2026, 12, 26, 15, 0);
      final acc1 = _account(id: 'a1', startingBalance: 100000);
      final acc2 = _account(id: 'a2', name: 'Swing', startingBalance: 200000);

      final txs = [
        AccountTransactionModel(
          id: 'tx1',
          accountId: 'a1',
          type: AccountTransactionType.deposit,
          amount: 25000,
          occurredAt: yesterday,
          createdAt: yesterday,
          updatedAt: yesterday,
        ),
        AccountTransactionModel(
          id: 'tx2',
          accountId: 'a1',
          type: AccountTransactionType.withdrawal,
          amount: 5000,
          occurredAt: today,
          createdAt: today,
          updatedAt: today,
        ),
      ];

      final trades = [
        _trade(
          id: 't1',
          accountId: 'a1',
          entry: 100,
          exit: 120,
          qty: 100,
          at: yesterday,
        ),
        _trade(
          id: 't2',
          accountId: 'a1',
          entry: 100,
          exit: 85,
          qty: 100,
          at: today,
        ),
        _trade(
          id: 't3',
          accountId: 'a2',
          entry: 100,
          exit: 150,
          qty: 100,
          at: today,
        ),
      ];

      final s1 = RiskEngine.computeAccountSummary(
        account: acc1,
        transactions: txs,
        trades: trades,
        today: today,
      );
      expect(s1.totalDeposits, 25000);
      expect(s1.totalWithdrawals, 5000);
      expect(s1.realizedPnl, closeTo(500, 0.01));
      expect(s1.liveEquity, closeTo(120500, 0.01));
      expect(s1.todayPnl, closeTo(-1500, 0.01));
      expect(s1.todayTradeCount, 1);

      final s2 = RiskEngine.computeAccountSummary(
        account: acc2,
        transactions: txs,
        trades: trades,
        today: today,
      );
      final combined = RiskEngine.computeCombinedEquity([s1, s2]);
      expect(combined.activeAccountCount, 2);
      expect(combined.totalLiveEquity, closeTo(325500, 0.01));
      expect(combined.totalTodayPnl, closeTo(3500, 0.01));
      expect(combined.totalTodayTrades, 2);
    });

    test('evaluateDailyRisk handles warning, fixed vs pct cap, and breach', () {
      final today = DateTime(2026, 12, 27, 14, 0);
      final acc = _account(
        startingBalance: 100000,
        dailyLossLimit: 5000,
        dailyLossLimitPct: 3.0, // 3% of live equity is stricter than ₹5,000
        maxTradesPerDay: 2,
      );

      final warningSummary = RiskEngine.computeAccountSummary(
        account: acc,
        transactions: const [],
        trades: [
          _trade(
            id: 'w1',
            accountId: 'acc-1',
            entry: 100,
            exit: 75,
            qty: 100,
            at: today,
          ), // -2500
        ],
        today: today,
      );
      final warningStatus = RiskEngine.evaluateDailyRisk(
        summary: warningSummary,
      );
      // live equity = 97500 -> 3% = 2925 -> 2500/2925 ≈ 85.4% => warning
      expect(warningStatus.level, DailyRiskLevel.warning);
      expect(warningStatus.effectiveLossLimit, closeTo(2925, 0.01));

      final breachedSummary = RiskEngine.computeAccountSummary(
        account: acc,
        transactions: const [],
        trades: [
          _trade(
            id: 'b1',
            accountId: 'acc-1',
            entry: 100,
            exit: 80,
            qty: 100,
            at: today,
          ), // -2000
          _trade(
            id: 'b2',
            accountId: 'acc-1',
            entry: 100,
            exit: 85,
            qty: 100,
            at: today,
          ), // -1500
        ],
        today: today,
      );
      final breachedStatus = RiskEngine.evaluateDailyRisk(
        summary: breachedSummary,
      );
      expect(breachedStatus.level, DailyRiskLevel.breached);
      expect(breachedStatus.lossLimitBreached, isTrue);
      expect(breachedStatus.tradeCountBreached, isTrue);
    });
  });
}
