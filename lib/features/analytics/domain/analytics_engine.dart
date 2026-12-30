import 'dart:math' as math;

import '../../../core/utils/formatters.dart';
import '../../../core/utils/trade_math.dart';
import '../../trades/domain/trade_models.dart';

/// Timeframe presets shared by the global Dashboard & Analytics filter bar.
enum DashboardTimeframe {
  day('1D'),
  d7('1W'),
  d30('1M'),
  year('1Y'),
  mtd('MTD'),
  ytd('YTD'),
  all('ALL');

  const DashboardTimeframe(this.label);
  final String label;
}

/// Global filter state synced across Dashboard and Analytics screens.
class DashboardFilterState {
  const DashboardFilterState({
    this.timeframe = DashboardTimeframe.all,
    this.accountId,
    this.market,
    this.tagId,
    this.setup,
  });

  final DashboardTimeframe timeframe;
  final String? accountId;
  final TradeMarket? market;
  final String? tagId;
  final String? setup;

  int get extraFilterCount {
    var count = 0;
    if (market != null) count++;
    if (tagId != null) count++;
    if (setup != null && setup!.isNotEmpty) count++;
    return count;
  }

  bool get hasAnyFilter =>
      timeframe != DashboardTimeframe.all ||
      accountId != null ||
      extraFilterCount > 0;

  DashboardFilterState copyWith({
    DashboardTimeframe? timeframe,
    String? accountId,
    bool clearAccountId = false,
    TradeMarket? market,
    bool clearMarket = false,
    String? tagId,
    bool clearTagId = false,
    String? setup,
    bool clearSetup = false,
  }) {
    return DashboardFilterState(
      timeframe: timeframe ?? this.timeframe,
      accountId: clearAccountId ? null : (accountId ?? this.accountId),
      market: clearMarket ? null : (market ?? this.market),
      tagId: clearTagId ? null : (tagId ?? this.tagId),
      setup: clearSetup ? null : (setup ?? this.setup),
    );
  }

  DashboardFilterState resetExtras() =>
      copyWith(clearMarket: true, clearTagId: true, clearSetup: true);
}

class EquityPoint {
  const EquityPoint({
    required this.index,
    required this.label,
    required this.cumulativePnl,
    required this.drawdownAmount,
    required this.drawdownPct,
  });

  final int index;
  final String label;
  final double cumulativePnl;
  final double drawdownAmount;
  final double drawdownPct;
}

class DistributionBin {
  const DistributionBin({
    required this.label,
    required this.count,
    required this.netPnl,
    required this.isNegative,
  });

  final String label;
  final int count;
  final double netPnl;
  final bool isNegative;
}

class BreakdownRow {
  const BreakdownRow({
    required this.label,
    required this.tradeCount,
    required this.winCount,
    required this.lossCount,
    required this.netPnl,
    required this.winRatePct,
    required this.profitFactor,
    required this.avgR,
  });

  final String label;
  final int tradeCount;
  final int winCount;
  final int lossCount;
  final double netPnl;
  final double winRatePct;
  final double profitFactor;
  final double? avgR;
}

class AnalyticsReport {
  AnalyticsReport({
    required this.tradeCount,
    required this.openCount,
    required this.winCount,
    required this.lossCount,
    required this.breakevenCount,
    required this.grossPnl,
    required this.totalCharges,
    required this.netPnl,
    required this.winRatePct,
    required this.profitFactor,
    required this.expectancy,
    required this.avgRMultiple,
    required this.avgWin,
    required this.avgLoss,
    required this.largestWin,
    required this.largestLoss,
    required this.maxDrawdown,
    required this.maxDrawdownPct,
    required this.currentDrawdown,
    required this.recoveryNeededPct,
    required List<EquityPoint> equityCurve,
    required this.rDistribution,
    required this.byWeekday,
    required this.byHour,
    required this.bySetup,
    required this.bySymbol,
    required this.byHoldingTime,
    required this.byMarket,
    required this.byDirection,
  }) : equityCurve = List.unmodifiable(equityCurve);

  final int tradeCount;
  final int openCount;
  final int winCount;
  final int lossCount;
  final int breakevenCount;
  final double grossPnl;
  final double totalCharges;
  final double netPnl;
  final double winRatePct;
  final double profitFactor;
  final double expectancy;
  final double? avgRMultiple;
  final double avgWin;
  final double avgLoss;
  final double largestWin;
  final double largestLoss;
  final double maxDrawdown;
  final double maxDrawdownPct;
  final double currentDrawdown;
  final double recoveryNeededPct;
  final List<EquityPoint> equityCurve;
  // Keep the full resolution series for metrics. Sample min/max points
  // in order for charts, including the worst drawdown in every bucket.
  late final List<EquityPoint> chartPoints = List.unmodifiable(
    _sampleChartPoints(),
  );

  List<EquityPoint> _sampleChartPoints() {
    if (equityCurve.length <= 240) return equityCurve;
    final out = <EquityPoint>[equityCurve.first];
    final step = ((equityCurve.length - 2) / 78).ceil();
    for (int i = 1; i < equityCurve.length - 1; i += step) {
      var low = i, high = i, dd = i;
      for (int j = i + 1; j < i + step && j < equityCurve.length - 1; j++) {
        final p = equityCurve[j];
        if (p.cumulativePnl < equityCurve[low].cumulativePnl) low = j;
        if (p.cumulativePnl > equityCurve[high].cumulativePnl) high = j;
        if (p.drawdownAmount > equityCurve[dd].drawdownAmount) dd = j;
      }
      for (final idx in ({low, high, dd}.toList()..sort())) {
        out.add(equityCurve[idx]);
      }
    }
    return out..add(equityCurve.last);
  }

  final List<DistributionBin> rDistribution;
  final List<BreakdownRow> byWeekday;
  final List<BreakdownRow> byHour;
  final List<BreakdownRow> bySetup;
  final List<BreakdownRow> bySymbol;
  final List<BreakdownRow> byHoldingTime;
  final List<BreakdownRow> byMarket;
  final List<BreakdownRow> byDirection;

  bool get isInDrawdown => currentDrawdown > 1e-6;
}

/// Pure Dart analytics calculation engine powering Dashboard & Analytics.
class AnalyticsEngine {
  const AnalyticsEngine._();

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  static DateTime? periodStart(DashboardFilterState filter, {DateTime? now}) {
    final clock = (now ?? DateTime.now()).toLocal();
    final startOfToday = DateTime(clock.year, clock.month, clock.day);

    DateTime? minDate;
    switch (filter.timeframe) {
      case DashboardTimeframe.day:
        minDate = startOfToday;
      case DashboardTimeframe.year:
        minDate = DateTime(clock.year - 1, clock.month, clock.day + 1);
      case DashboardTimeframe.d7:
        minDate = DateTime(clock.year, clock.month, clock.day - 6);
      case DashboardTimeframe.d30:
        minDate = DateTime(clock.year, clock.month, clock.day - 29);
      case DashboardTimeframe.mtd:
        minDate = DateTime(clock.year, clock.month, 1);
      case DashboardTimeframe.ytd:
        minDate = DateTime(clock.year, 1, 1);
      case DashboardTimeframe.all:
        minDate = null;
    }

    return minDate;
  }

  static List<TradeRecord> filterTrades(
    Iterable<TradeRecord> trades,
    DashboardFilterState filter, {
    DateTime? now,
  }) {
    final minDate = periodStart(filter, now: now);
    return trades.expand((trade) => trade.byExitDay).where((t) {
      if (filter.accountId != null && t.accountId != filter.accountId) {
        return false;
      }
      if (filter.market != null && t.market != filter.market) {
        return false;
      }
      if (filter.tagId != null && !t.tagIds.contains(filter.tagId)) {
        return false;
      }
      if (filter.setup != null && filter.setup!.isNotEmpty) {
        if ((t.setup ?? '').toLowerCase() != filter.setup!.toLowerCase()) {
          return false;
        }
      }
      if (minDate != null) {
        final refDate = t.exitAt ?? t.entryAt;
        if (refDate.isBefore(minDate)) return false;
      }
      return true;
    }).toList();
  }

  static List<TradeRecord> groupPositions(Iterable<TradeRecord> exits) {
    // Count one position per report while replaying each day's proceeds.
    final grouped = <String, TradeRecord>{};
    for (final t in exits) {
      final previous = grouped[t.id];
      if (previous == null) {
        grouped[t.id] = t;
        continue;
      }
      final qty = previous.quantity + t.quantity;
      grouped[t.id] = t.copyWith(
        quantity: qty,
        exitPrice:
            (previous.quantity * previous.exitPrice! +
                t.quantity * t.exitPrice!) /
            qty,
        brokerage: previous.totalCharges + t.totalCharges,
        stt: 0,
        gst: 0,
        slippage: 0,
        otherCharges: 0,
      );
    }
    return grouped.values.toList();
  }

  static AnalyticsReport buildReport(
    List<TradeRecord> trades, {
    double startingCapital = 0,
    List<(DateTime, double)> cashFlows = const [],
    bool includeBreakdowns = true,
  }) {
    final openCount = trades
        .where((t) => t.status == TradeStatus.open && t.totalExitQty <= 0)
        .length;
    final exits =
        trades
            .expand((trade) => trade.byExitDay)
            .where((t) => t.status == TradeStatus.closed || t.totalExitQty > 0)
            .toList()
          ..sort(
            (a, b) => (a.exitAt ?? a.entryAt).compareTo(b.exitAt ?? b.entryAt),
          );

    final realized = groupPositions(exits);
    final summaries = realized
        .map(
          (t) => ClosedTradeSummary(
            grossPnl: t.grossPnl,
            charges: t.totalCharges,
            rMultiple: t.rMultiple,
          ),
        )
        .toList();
    final baseMetrics = TradeMath.summarize(summaries);

    var largestWin = 0.0;
    var largestLoss = 0.0;
    for (final t in realized) {
      final net = t.netPnl;
      if (net > largestWin) largestWin = net;
      if (net < largestLoss) largestLoss = net;
    }

    // Build cumulative equity + drawdown series.
    final curve = <EquityPoint>[
      const EquityPoint(
        index: 0,
        label: 'Start',
        cumulativePnl: 0,
        drawdownAmount: 0,
        drawdownPct: 0,
      ),
    ];

    var cumulative = 0.0;
    var peakPnl = 0.0;
    var maxDd = 0.0;
    var maxDdPct = 0.0;

    final flows = cashFlows.toList()..sort((a, b) => a.$1.compareTo(b.$1));
    var next = 0;
    var capital = startingCapital;
    for (var i = 0; i < exits.length; i++) {
      final t = exits[i];
      while (next < flows.length &&
          !flows[next].$1.isAfter(t.exitAt ?? t.entryAt)) {
        capital += flows[next++].$2;
      }
      cumulative += t.netPnl;
      peakPnl = math.max(peakPnl, cumulative);
      final dd = peakPnl - cumulative;
      final peakEquity = capital + peakPnl;
      final ddPct = peakEquity > 0 ? (dd / peakEquity) * 100 : 0.0;

      if (dd > maxDd) maxDd = dd;
      if (ddPct > maxDdPct) maxDdPct = ddPct;

      curve.add(
        EquityPoint(
          index: i + 1,
          label: AppFormatters.shortDate(t.exitAt ?? t.entryAt),
          cumulativePnl: cumulative,
          drawdownAmount: dd,
          drawdownPct: ddPct,
        ),
      );
    }

    final currentDd = peakPnl - cumulative;
    final currentEquity =
        capital +
        cumulative +
        flows.skip(next).fold<double>(0, (sum, f) => sum + f.$2);
    final recoveryNeededPct = (currentDd > 0 && currentEquity > 0)
        ? (currentDd / currentEquity) * 100
        : 0.0;

    return AnalyticsReport(
      tradeCount: baseMetrics.tradeCount,
      openCount: openCount,
      winCount: baseMetrics.winCount,
      lossCount: baseMetrics.lossCount,
      breakevenCount: baseMetrics.breakevenCount,
      grossPnl: baseMetrics.grossPnl,
      totalCharges: baseMetrics.totalCharges,
      netPnl: baseMetrics.netPnl,
      winRatePct: baseMetrics.winRatePct,
      profitFactor: baseMetrics.profitFactor,
      expectancy: baseMetrics.expectancy,
      avgRMultiple: baseMetrics.avgRMultiple,
      avgWin: baseMetrics.avgWin,
      avgLoss: baseMetrics.avgLoss,
      largestWin: largestWin,
      largestLoss: largestLoss,
      maxDrawdown: maxDd,
      maxDrawdownPct: maxDdPct,
      currentDrawdown: currentDd,
      recoveryNeededPct: recoveryNeededPct,
      equityCurve: curve,
      rDistribution: includeBreakdowns
          ? _buildRDistribution(realized)
          : const [],
      byWeekday: includeBreakdowns
          ? _buildWeekdayBreakdown(realized)
          : const [],
      byHour: includeBreakdowns ? _buildHourBreakdown(realized) : const [],
      bySetup: !includeBreakdowns
          ? const []
          : _buildBreakdown(
              realized,
              (t) => (t.setup != null && t.setup!.trim().isNotEmpty)
                  ? t.setup!.trim()
                  : 'Untagged Setup',
            ),
      bySymbol: includeBreakdowns
          ? _buildBreakdown(realized, (t) => t.symbol)
          : const [],
      byHoldingTime: includeBreakdowns
          ? _buildHoldingTimeBreakdown(realized)
          : const [],
      byMarket: includeBreakdowns
          ? _buildBreakdown(realized, (t) => t.market.label)
          : const [],
      byDirection: !includeBreakdowns
          ? const []
          : _buildBreakdown(
              realized,
              (t) => t.direction == TradeDirection.long ? 'Long' : 'Short',
            ),
    );
  }

  static List<DistributionBin> _buildRDistribution(List<TradeRecord> trades) {
    final labels = ['< -1R', '-1–0R', '0–1R', '1–2R', '2–3R', '3R+'];
    final counts = List<int>.filled(labels.length, 0);
    final pnls = List<double>.filled(labels.length, 0);

    for (final t in trades) {
      final r = t.rMultiple;
      if (r == null) continue;
      final bucket = r < -1
          ? 0
          : r < 0
          ? 1
          : r < 1
          ? 2
          : r < 2
          ? 3
          : r < 3
          ? 4
          : 5;
      counts[bucket]++;
      pnls[bucket] += t.netPnl;
    }

    return [
      for (var i = 0; i < labels.length; i++)
        DistributionBin(
          label: labels[i],
          count: counts[i],
          netPnl: pnls[i],
          isNegative: i < 2,
        ),
    ];
  }

  static List<BreakdownRow> _buildWeekdayBreakdown(List<TradeRecord> trades) {
    final rows = _buildBreakdown(
      trades,
      (t) => _weekdays[(t.entryAt.weekday - 1).clamp(0, 6)],
      sortByPnl: false,
    );
    rows.sort(
      (a, b) =>
          _weekdays.indexOf(a.label).compareTo(_weekdays.indexOf(b.label)),
    );
    return rows;
  }

  static List<BreakdownRow> _buildHourBreakdown(List<TradeRecord> trades) {
    final grouped = <int, List<TradeRecord>>{};
    for (final t in trades) {
      grouped.putIfAbsent(t.entryAt.hour, () => []).add(t);
    }
    final hours = grouped.keys.toList()..sort();
    return hours.map((hour) {
      final h12 = hour % 12 == 0 ? 12 : hour % 12;
      final period = hour >= 12 ? 'PM' : 'AM';
      return _summarizeBucket('$h12 $period', grouped[hour]!);
    }).toList();
  }

  static List<BreakdownRow> _buildHoldingTimeBreakdown(
    List<TradeRecord> trades,
  ) {
    const order = [
      'Scalp (<30m)',
      'Intraday (30m–6h)',
      'Short Swing (6h–3d)',
      'Swing (3d+)',
    ];
    final rows = _buildBreakdown(trades, (t) {
      final exit = t.exitAt;
      if (exit == null) return order[1];
      final minutes = exit.difference(t.entryAt).inMinutes.abs();
      if (minutes < 30) return order[0];
      if (minutes < 360) return order[1];
      if (minutes < 4320) return order[2];
      return order[3];
    }, sortByPnl: false);
    rows.sort(
      (a, b) => order.indexOf(a.label).compareTo(order.indexOf(b.label)),
    );
    return rows;
  }

  static List<BreakdownRow> _buildBreakdown(
    List<TradeRecord> trades,
    String Function(TradeRecord trade) keySelector, {
    bool sortByPnl = true,
  }) {
    final grouped = <String, List<TradeRecord>>{};
    for (final t in trades) {
      final key = keySelector(t);
      grouped.putIfAbsent(key, () => []).add(t);
    }
    final rows = grouped.entries
        .map((e) => _summarizeBucket(e.key, e.value))
        .toList();
    if (sortByPnl) {
      rows.sort((a, b) => b.netPnl.compareTo(a.netPnl));
    }
    return rows;
  }

  static BreakdownRow _summarizeBucket(String label, List<TradeRecord> bucket) {
    final m = TradeMath.summarize(
      bucket
          .map(
            (t) => ClosedTradeSummary(
              grossPnl: t.grossPnl,
              charges: t.totalCharges,
              rMultiple: t.rMultiple,
            ),
          )
          .toList(),
    );
    return BreakdownRow(
      label: label,
      tradeCount: m.tradeCount,
      winCount: m.winCount,
      lossCount: m.lossCount,
      netPnl: m.netPnl,
      winRatePct: m.winRatePct,
      profitFactor: m.profitFactor,
      avgR: m.avgRMultiple,
    );
  }
}
