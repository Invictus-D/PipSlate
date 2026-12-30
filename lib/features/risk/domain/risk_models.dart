import '../../../core/utils/trade_math.dart';
import '../../trades/domain/trade_models.dart';

enum AccountTransactionType {
  deposit('deposit', 'Deposit'),
  withdrawal('withdrawal', 'Withdrawal');

  const AccountTransactionType(this.key, this.label);
  final String key;
  final String label;

  static AccountTransactionType fromKey(String key) {
    return key == 'withdrawal'
        ? AccountTransactionType.withdrawal
        : AccountTransactionType.deposit;
  }
}

class AccountTransactionModel {
  const AccountTransactionModel({
    required this.id,
    required this.accountId,
    required this.type,
    required this.amount,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    this.note,
  });

  final String id;
  final String accountId;
  final AccountTransactionType type;
  final double amount;
  final String? note;
  final DateTime occurredAt;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class AccountModel {
  const AccountModel({
    required this.id,
    required this.name,
    required this.marketType,
    required this.createdAt,
    required this.updatedAt,
    this.broker,
    this.currency = 'INR',
    this.startingBalance = 0,
    this.dailyLossLimit,
    this.dailyLossLimitPct,
    this.maxTradesPerDay,
    this.defaultRiskPct = 1.0,
    this.isArchived = false,
  });

  final String id;
  final String name;
  final String? broker;
  final String marketType;
  final String currency;
  final double startingBalance;
  final double? dailyLossLimit;
  final double? dailyLossLimitPct;
  final int? maxTradesPerDay;
  final double defaultRiskPct;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get currencySymbol => switch (currency.toUpperCase()) {
    'USD' => r'$',
    'EUR' => '€',
    'GBP' => '£',
    'INR' => '₹',
    _ => currency.toUpperCase(),
  };

  AccountModel copyWith({
    String? id,
    String? name,
    String? broker,
    String? marketType,
    String? currency,
    double? startingBalance,
    double? dailyLossLimit,
    bool clearDailyLossLimit = false,
    double? dailyLossLimitPct,
    bool clearDailyLossLimitPct = false,
    int? maxTradesPerDay,
    bool clearMaxTradesPerDay = false,
    double? defaultRiskPct,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      broker: broker ?? this.broker,
      marketType: marketType ?? this.marketType,
      currency: currency ?? this.currency,
      startingBalance: startingBalance ?? this.startingBalance,
      dailyLossLimit: clearDailyLossLimit
          ? null
          : (dailyLossLimit ?? this.dailyLossLimit),
      dailyLossLimitPct: clearDailyLossLimitPct
          ? null
          : (dailyLossLimitPct ?? this.dailyLossLimitPct),
      maxTradesPerDay: clearMaxTradesPerDay
          ? null
          : (maxTradesPerDay ?? this.maxTradesPerDay),
      defaultRiskPct: defaultRiskPct ?? this.defaultRiskPct,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AccountBalanceSummary {
  const AccountBalanceSummary({
    required this.account,
    required this.totalDeposits,
    required this.totalWithdrawals,
    required this.realizedPnl,
    required this.liveEquity,
    required this.todayPnl,
    required this.todayTradeCount,
    required this.totalTradeCount,
    required this.openTradeCount,
  });

  final AccountModel account;
  final double totalDeposits;
  final double totalWithdrawals;
  final double realizedPnl;
  final double liveEquity;
  final double todayPnl;
  final int todayTradeCount;
  final int totalTradeCount;
  final int openTradeCount;

  double get netTransfers => totalDeposits - totalWithdrawals;
}

class CombinedPortfolioSummary {
  const CombinedPortfolioSummary({
    required this.activeAccountCount,
    required this.totalStartingBalance,
    required this.totalDeposits,
    required this.totalWithdrawals,
    required this.totalRealizedPnl,
    required this.totalLiveEquity,
    required this.totalTodayPnl,
    required this.totalTodayTrades,
  });

  final int activeAccountCount;
  final double totalStartingBalance;
  final double totalDeposits;
  final double totalWithdrawals;
  final double totalRealizedPnl;
  final double totalLiveEquity;
  final double totalTodayPnl;
  final int totalTodayTrades;
}

class PositionSizeInput {
  const PositionSizeInput({
    required this.accountBalance,
    required this.riskPct,
    required this.entryPrice,
    required this.stopLoss,
    this.lotSize,
    this.tickValue,
    this.lotStep = 1,
  });

  final double accountBalance;
  final double riskPct;
  final double entryPrice;
  final double stopLoss;
  final double? lotSize;
  final double? tickValue;
  final double lotStep;
}

class PositionSizeResult {
  const PositionSizeResult({
    required this.isValid,
    this.validationError,
    this.direction = TradeDirection.long,
    this.riskAmount = 0,
    this.perUnitRisk = 0,
    this.quantity = 0,
    this.lots,
    this.positionValue = 0,
    this.target1R = 0,
    this.target2R = 0,
    this.target3R = 0,
    this.projected1R = 0,
    this.projected2R = 0,
    this.projected3R = 0,
  });

  final bool isValid;
  final String? validationError;
  final TradeDirection direction;
  final double riskAmount;
  final double perUnitRisk;
  final double quantity;
  final double? lots;
  final double positionValue;
  final double target1R;
  final double target2R;
  final double target3R;
  final double projected1R;
  final double projected2R;
  final double projected3R;
}

enum DailyRiskLevel { safe, warning, breached }

class DailyRiskStatus {
  const DailyRiskStatus({
    required this.accountId,
    required this.accountName,
    required this.currency,
    required this.todayPnl,
    required this.todayTradeCount,
    required this.level,
    required this.lossLimitBreached,
    required this.tradeCountBreached,
    required this.summaryMessage,
    this.effectiveLossLimit,
    this.maxTradesPerDay,
    this.lossUsedPct = 0,
  });

  final String accountId;
  final String accountName;
  final String currency;
  final double todayPnl;
  final int todayTradeCount;
  final double? effectiveLossLimit;
  final int? maxTradesPerDay;
  final double lossUsedPct;
  final DailyRiskLevel level;
  final bool lossLimitBreached;
  final bool tradeCountBreached;
  final String summaryMessage;

  bool get hasAnyLimit =>
      (effectiveLossLimit != null && effectiveLossLimit! > 0) ||
      (maxTradesPerDay != null && maxTradesPerDay! > 0);
}

/// Optional route payload for pre-filling `TradeFormScreen` from the Position Size Calculator.
class TradePrefillArgs {
  const TradePrefillArgs({
    this.accountId,
    this.direction,
    this.market,
    this.entryPrice,
    this.stopLoss,
    this.takeProfit,
    this.quantity,
    this.lotSize,
    this.rationale,
    this.quoteRate = 1,
  });

  final String? accountId;
  final TradeDirection? direction;
  final TradeMarket? market;
  final double? entryPrice;
  final double? stopLoss;
  final double? takeProfit;
  final double? quantity;
  final double? lotSize;
  final String? rationale;
  final double quoteRate;
}

/// Pure Dart calculation engine for Phase 6 Multi-Account Equity,
/// Position Sizing, and Daily Risk Limit Alerts.
class RiskEngine {
  const RiskEngine._();

  /// Computes recommended position size, lot rounding, risk amount,
  /// position value, and projected `1R`/`2R`/`3R` targets.
  static PositionSizeResult calculatePositionSize(PositionSizeInput input) {
    if (![
      input.accountBalance,
      input.riskPct,
      input.entryPrice,
      input.stopLoss,
      input.lotStep,
      input.lotSize ?? 1.0,
      input.tickValue ?? 1.0,
    ].every((n) => n.isFinite && n > 0)) {
      return const PositionSizeResult(
        isValid: false,
        validationError:
            'Enter positive values for balance, prices, risk and size.',
      );
    }
    if (input.accountBalance <= 0) {
      return const PositionSizeResult(
        isValid: false,
        validationError: 'Enter an account balance greater than 0.',
      );
    }
    if (input.riskPct <= 0 || input.riskPct > 100) {
      return const PositionSizeResult(
        isValid: false,
        validationError: 'Risk % must be between 0 and 100.',
      );
    }
    if (input.entryPrice <= 0 || input.stopLoss <= 0) {
      return const PositionSizeResult(
        isValid: false,
        validationError: 'Entry price and stop loss must be greater than 0.',
      );
    }
    final priceDiff = (input.entryPrice - input.stopLoss).abs();
    if (priceDiff <= 1e-9) {
      return const PositionSizeResult(
        isValid: false,
        validationError: 'Stop loss cannot equal entry price.',
      );
    }

    final direction = input.entryPrice > input.stopLoss
        ? TradeDirection.long
        : TradeDirection.short;
    final riskAmount = input.accountBalance * (input.riskPct / 100.0);
    final multiplier = (input.tickValue != null && input.tickValue! > 0)
        ? input.tickValue!
        : 1.0;
    final perUnitRisk = priceDiff * multiplier;

    final rawQty = riskAmount / perUnitRisk;
    double? lots;
    double finalQty;
    if (input.lotSize != null && input.lotSize! > 0) {
      final steps = rawQty / input.lotSize! / input.lotStep;
      if (!steps.isFinite) {
        return const PositionSizeResult(
          isValid: false,
          validationError: 'Check units and step.',
        );
      }
      lots = (steps + 1e-10).floor() * input.lotStep;
      if (lots * input.lotSize! > rawQty * (1 + 1e-12)) {
        lots = (steps.floor() * input.lotStep);
      }
      finalQty = lots * input.lotSize!;
    } else {
      if (!rawQty.isFinite) {
        return const PositionSizeResult(
          isValid: false,
          validationError: 'Check price distance.',
        );
      }
      finalQty = (rawQty * 1e10).floorToDouble() / 1e10;
    }

    final actualRisk = finalQty * perUnitRisk;
    final positionValue = finalQty * input.entryPrice * multiplier;
    final sign = direction == TradeDirection.long ? 1.0 : -1.0;

    return PositionSizeResult(
      isValid: true,
      direction: direction,
      riskAmount: actualRisk,
      perUnitRisk: perUnitRisk,
      quantity: finalQty,
      lots: lots,
      positionValue: positionValue,
      target1R: input.entryPrice + sign * priceDiff,
      target2R: input.entryPrice + sign * priceDiff * 2,
      target3R: input.entryPrice + sign * priceDiff * 3,
      projected1R: actualRisk,
      projected2R: actualRisk * 2,
      projected3R: actualRisk * 3,
    );
  }

  /// Summarizes an account's deposits, withdrawals, realized P&L, live equity,
  /// and today's trading metrics.
  static AccountBalanceSummary computeAccountSummary({
    required AccountModel account,
    required List<AccountTransactionModel> transactions,
    required List<TradeRecord> trades,
    DateTime? today,
  }) {
    final now = today ?? DateTime.now();
    final localDay = now.toLocal();
    bool isToday(DateTime date) {
      final local = date.toLocal();
      return local.year == localDay.year &&
          local.month == localDay.month &&
          local.day == localDay.day;
    }

    var deposits = 0.0;
    var withdrawals = 0.0;
    for (final tx in transactions) {
      if (tx.accountId != account.id) continue;
      if (tx.type == AccountTransactionType.deposit) {
        deposits += tx.amount;
      } else {
        withdrawals += tx.amount;
      }
    }

    var realizedPnl = 0.0;
    var todayPnl = 0.0;
    var todayTradeCount = 0;
    var totalTradeCount = 0;
    var openTradeCount = 0;

    for (final t in trades) {
      if (t.accountId != account.id) continue;
      totalTradeCount++;
      if (t.status == TradeStatus.open) openTradeCount++;
      if (t.status == TradeStatus.closed || t.totalExitQty > 0) {
        realizedPnl += t.netPnl;
        for (final slice in t.byExitDay) {
          if (isToday(slice.exitAt ?? slice.entryAt)) {
            todayPnl += slice.netPnl;
          }
        }
      }

      if (isToday(t.entryAt)) todayTradeCount++;
    }

    final liveEquity =
        account.startingBalance + deposits - withdrawals + realizedPnl;

    return AccountBalanceSummary(
      account: account,
      totalDeposits: deposits,
      totalWithdrawals: withdrawals,
      realizedPnl: realizedPnl,
      liveEquity: liveEquity,
      todayPnl: todayPnl,
      todayTradeCount: todayTradeCount,
      totalTradeCount: totalTradeCount,
      openTradeCount: openTradeCount,
    );
  }

  /// Combines live portfolio totals across all supplied (active) accounts.
  static CombinedPortfolioSummary computeCombinedEquity(
    List<AccountBalanceSummary> summaries,
  ) {
    var start = 0.0;
    var deposits = 0.0;
    var withdrawals = 0.0;
    var realized = 0.0;
    var equity = 0.0;
    var todayPnl = 0.0;
    var todayTrades = 0;

    for (final s in summaries) {
      start += s.account.startingBalance;
      deposits += s.totalDeposits;
      withdrawals += s.totalWithdrawals;
      realized += s.realizedPnl;
      equity += s.liveEquity;
      todayPnl += s.todayPnl;
      todayTrades += s.todayTradeCount;
    }

    return CombinedPortfolioSummary(
      activeAccountCount: summaries.length,
      totalStartingBalance: start,
      totalDeposits: deposits,
      totalWithdrawals: withdrawals,
      totalRealizedPnl: realized,
      totalLiveEquity: equity,
      totalTodayPnl: todayPnl,
      totalTodayTrades: todayTrades,
    );
  }

  /// Evaluates daily max loss (fixed amount or % of account equity, taking the
  /// stricter lower cap if both are set) and max trades/day limits.
  static DailyRiskStatus evaluateDailyRisk({
    required AccountBalanceSummary summary,
    double warningThresholdPct = 75,
  }) {
    final acc = summary.account;
    final fixedLimit = (acc.dailyLossLimit != null && acc.dailyLossLimit! > 0)
        ? acc.dailyLossLimit!
        : null;
    final baseCapital = summary.liveEquity > 0
        ? summary.liveEquity
        : acc.startingBalance;
    final pctLimit =
        (acc.dailyLossLimitPct != null &&
            acc.dailyLossLimitPct! > 0 &&
            baseCapital > 0)
        ? baseCapital * (acc.dailyLossLimitPct! / 100.0)
        : null;

    double? effectiveLimit;
    if (fixedLimit != null && pctLimit != null) {
      effectiveLimit = fixedLimit < pctLimit ? fixedLimit : pctLimit;
    } else {
      effectiveLimit = fixedLimit ?? pctLimit;
    }

    final maxTrades = (acc.maxTradesPerDay != null && acc.maxTradesPerDay! > 0)
        ? acc.maxTradesPerDay
        : null;

    final currentLoss = summary.todayPnl < 0 ? summary.todayPnl.abs() : 0.0;
    final lossUsedPct = (effectiveLimit != null && effectiveLimit > 0)
        ? ((currentLoss / effectiveLimit) * 100.0).clamp(0.0, 999.0)
        : 0.0;

    final lossBreached =
        effectiveLimit != null &&
        effectiveLimit > 0 &&
        currentLoss >= effectiveLimit;
    final tradesBreached =
        maxTrades != null && summary.todayTradeCount >= maxTrades;

    final lossWarning =
        !lossBreached &&
        effectiveLimit != null &&
        lossUsedPct >= warningThresholdPct;
    final tradesWarning =
        !tradesBreached &&
        maxTrades != null &&
        maxTrades >= 2 &&
        summary.todayTradeCount == maxTrades - 1;

    final level = (lossBreached || tradesBreached)
        ? DailyRiskLevel.breached
        : (lossWarning || tradesWarning)
        ? DailyRiskLevel.warning
        : DailyRiskLevel.safe;

    String message;
    if (lossBreached && tradesBreached) {
      message =
          '${acc.name}: Daily loss limit & max trades ($maxTrades) reached.';
    } else if (lossBreached) {
      message = '${acc.name}: Daily loss limit hit (${lossUsedPct.round()}%).';
    } else if (tradesBreached) {
      message =
          '${acc.name}: Max trades/day limit reached (${summary.todayTradeCount}/$maxTrades).';
    } else if (lossWarning) {
      message =
          '${acc.name}: Approaching daily loss limit (${lossUsedPct.round()}% used).';
    } else if (tradesWarning) {
      message =
          '${acc.name}: 1 trade left before daily limit (${summary.todayTradeCount}/$maxTrades).';
    } else if (effectiveLimit != null || maxTrades != null) {
      message = '${acc.name}: Within daily risk limits.';
    } else {
      message = '${acc.name}: No daily limits configured.';
    }

    return DailyRiskStatus(
      accountId: acc.id,
      accountName: acc.name,
      currency: acc.currency,
      todayPnl: summary.todayPnl,
      todayTradeCount: summary.todayTradeCount,
      effectiveLossLimit: effectiveLimit,
      maxTradesPerDay: maxTrades,
      lossUsedPct: lossUsedPct,
      level: level,
      lossLimitBreached: lossBreached,
      tradeCountBreached: tradesBreached,
      summaryMessage: message,
    );
  }
}
