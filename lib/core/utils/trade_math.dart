import 'dart:math' as math;

/// Pure Dart direction enum matching DB `direction` column values.
enum TradeDirection { long, short }

/// Single entry or exit fill for weighted-average scaling calculations.
class ExecutionLeg {
  const ExecutionLeg({
    required this.price,
    required this.quantity,
    this.charges = 0,
  });

  final double price;
  final double quantity;
  final double charges;
}

/// Breakdown of transaction costs deducted from Gross P&L.
class TradeCharges {
  const TradeCharges({
    this.brokerage = 0,
    this.stt = 0,
    this.gst = 0,
    this.otherCharges = 0,
    this.slippage = 0,
  });

  final double brokerage;
  final double stt;
  final double gst;
  final double otherCharges;
  final double slippage;

  double get total => brokerage + stt + gst + otherCharges + slippage;
}

/// Aggregated analytics summary for closed trades.
class PerformanceMetrics {
  const PerformanceMetrics({
    required this.tradeCount,
    required this.winCount,
    required this.lossCount,
    required this.breakevenCount,
    required this.grossPnl,
    required this.totalCharges,
    required this.netPnl,
    required this.winRatePct,
    required this.profitFactor,
    required this.expectancy,
    required this.avgWin,
    required this.avgLoss,
    required this.avgRMultiple,
    required this.maxDrawdown,
  });

  final int tradeCount;
  final int winCount;
  final int lossCount;
  final int breakevenCount;
  final double grossPnl;
  final double totalCharges;
  final double netPnl;
  final double winRatePct;
  final double profitFactor;
  final double expectancy;
  final double avgWin;
  final double avgLoss;
  final double? avgRMultiple;
  final double maxDrawdown;
}

/// Minimal closed-trade input needed by [TradeMath.summarize].
class ClosedTradeSummary {
  const ClosedTradeSummary({
    required this.grossPnl,
    required this.charges,
    this.rMultiple,
  });

  final double grossPnl;
  final double charges;
  final double? rMultiple;

  double get netPnl => grossPnl - charges;
}

/// Pure Dart calculation engine for P&L, scaling, R-multiples, and KPIs.
/// Zero Flutter/Drift dependencies so it stays fast and unit-testable.
class TradeMath {
  const TradeMath._();

  static double weightedAveragePrice(List<ExecutionLeg> legs) {
    var totalQty = 0.0;
    var weightedSum = 0.0;
    for (final leg in legs) {
      if (leg.quantity <= 0) continue;
      totalQty += leg.quantity;
      weightedSum += leg.price * leg.quantity;
    }
    if (totalQty == 0) return 0;
    return weightedSum / totalQty;
  }

  static double totalQuantity(List<ExecutionLeg> legs) {
    var sum = 0.0;
    for (final leg in legs) {
      if (leg.quantity > 0) sum += leg.quantity;
    }
    return sum;
  }

  static double calculateGrossPnl({
    required TradeDirection direction,
    required double entryPrice,
    required double exitPrice,
    required double quantity,
  }) {
    if (!quantity.isFinite ||
        !entryPrice.isFinite ||
        !exitPrice.isFinite ||
        quantity <= 0) {
      return 0;
    }
    final priceDelta = direction == TradeDirection.long
        ? (exitPrice - entryPrice)
        : (entryPrice - exitPrice);
    return priceDelta * quantity;
  }

  static double calculateNetPnl({
    required double grossPnl,
    required TradeCharges charges,
  }) {
    return grossPnl - charges.total;
  }

  /// Calculates realized R-multiple from planned stop loss risk.
  /// Returns `null` if stop loss is missing or produces zero/invalid risk.
  static double? calculateRMultiple({
    required TradeDirection direction,
    required double entryPrice,
    required double? stopLoss,
    required double quantity,
    required double netPnl,
  }) {
    if (stopLoss == null || quantity <= 0) return null;
    final riskPerUnit = direction == TradeDirection.long
        ? (entryPrice - stopLoss)
        : (stopLoss - entryPrice);
    final plannedRisk = riskPerUnit * quantity;
    if (plannedRisk <= 0) return null;
    return netPnl / plannedRisk;
  }

  /// Calculates position quantity for a desired account risk %.
  static double calculatePositionSize({
    required double accountBalance,
    required double riskPct,
    required double entryPrice,
    required double stopLoss,
  }) {
    final riskAmount = accountBalance * (riskPct / 100);
    final perUnitRisk = (entryPrice - stopLoss).abs();
    if (riskAmount <= 0 || perUnitRisk <= 0) return 0;
    return riskAmount / perUnitRisk;
  }

  static PerformanceMetrics summarize(List<ClosedTradeSummary> trades) {
    if (trades.isEmpty) {
      return const PerformanceMetrics(
        tradeCount: 0,
        winCount: 0,
        lossCount: 0,
        breakevenCount: 0,
        grossPnl: 0,
        totalCharges: 0,
        netPnl: 0,
        winRatePct: 0,
        profitFactor: 0,
        expectancy: 0,
        avgWin: 0,
        avgLoss: 0,
        avgRMultiple: null,
        maxDrawdown: 0,
      );
    }

    var winCount = 0;
    var lossCount = 0;
    var breakevenCount = 0;
    var grossSum = 0.0;
    var chargesSum = 0.0;
    var netSum = 0.0;
    var winTotal = 0.0;
    var lossTotalAbs = 0.0;

    var rSum = 0.0;
    var rCount = 0;

    var equity = 0.0;
    var peak = 0.0;
    var maxDd = 0.0;

    for (final t in trades) {
      final net = t.netPnl;
      grossSum += t.grossPnl;
      chargesSum += t.charges;
      netSum += net;

      if (net > 0) {
        winCount++;
        winTotal += net;
      } else if (net < 0) {
        lossCount++;
        lossTotalAbs += net.abs();
      } else {
        breakevenCount++;
      }

      if (t.rMultiple != null) {
        rSum += t.rMultiple!;
        rCount++;
      }

      equity += net;
      peak = math.max(peak, equity);
      final dd = peak - equity;
      if (dd > maxDd) maxDd = dd;
    }

    final count = trades.length;
    final winRatePct = (winCount / count) * 100;
    final avgWin = winCount == 0 ? 0.0 : winTotal / winCount;
    final avgLoss = lossCount == 0 ? 0.0 : lossTotalAbs / lossCount;
    final profitFactor = lossTotalAbs == 0
        ? (winTotal > 0 ? double.infinity : 0.0)
        : winTotal / lossTotalAbs;
    final expectancy = netSum / count;

    return PerformanceMetrics(
      tradeCount: count,
      winCount: winCount,
      lossCount: lossCount,
      breakevenCount: breakevenCount,
      grossPnl: grossSum,
      totalCharges: chargesSum,
      netPnl: netSum,
      winRatePct: winRatePct,
      profitFactor: profitFactor,
      expectancy: expectancy,
      avgWin: avgWin,
      avgLoss: avgLoss,
      avgRMultiple: rCount == 0 ? null : rSum / rCount,
      maxDrawdown: maxDd,
    );
  }
}
