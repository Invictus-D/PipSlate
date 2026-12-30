import '../../core/widgets/floating_nav_dock.dart';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../trades/application/trades_controller.dart';
import '../trades/domain/trade_models.dart';
import 'application/analytics_controller.dart';
import 'domain/analytics_engine.dart';
import 'widgets/dashboard_filter_bar.dart';

/// Phase 3 full Analytics & Performance Metrics screen:
/// - Gross/Net P&L, Charges, Win/Loss/BE, PF, Expectancy (₹ & R), Avg/Largest W/L
/// - Equity Curve + Drawdown Histogram + Max DD (₹ & %) + Recovery tracking
/// - R-Multiple Distribution Bar Chart
/// - Multi-dimension Breakdown Reports (Day, Hour, Setup, Symbol, Hold Time, Market, Side)
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

enum _BreakdownTab {
  weekday('Day'),
  hour('Hour'),
  setup('Setup'),
  symbol('Symbol'),
  holding('Hold Time'),
  market('Market'),
  direction('Side');

  const _BreakdownTab(this.label);
  final String label;
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  final _activeTab = ValueNotifier(_BreakdownTab.weekday);

  @override
  void dispose() {
    _activeTab.dispose();
    super.dispose();
  }

  List<BreakdownRow> _rowsForTab(AnalyticsReport report, _BreakdownTab tab) {
    return switch (tab) {
      _BreakdownTab.weekday => report.byWeekday,
      _BreakdownTab.hour => report.byHour,
      _BreakdownTab.setup => report.bySetup,
      _BreakdownTab.symbol => report.bySymbol,
      _BreakdownTab.holding => report.byHoldingTime,
      _BreakdownTab.market => report.byMarket,
      _BreakdownTab.direction => report.byDirection,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reportAsync = ref.watch(analyticsReportProvider);
    final report = reportAsync.isLoading ? null : reportAsync.value;
    final currency = ref.watch(activeCurrencyProvider);
    final totalTrades = ref.watch(allTradesStreamProvider.select((trades) => trades.value?.length ?? 0));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 156),
                child: const GlobalAccountPill(),
              ),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, dockInset(context)),
            sliver: SliverList.list(
              children: [
          const GlobalAnalyticsFilterBar(),
          const SizedBox(height: 16),

          if (reportAsync.hasError && !reportAsync.isLoading)
            const Center(child: Text('Could not calculate analytics.'))
          else if (report == null)
            const Center(child: CircularProgressIndicator())
          else if (report.tradeCount == 0)
            AppCard(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  Icon(Icons.analytics_outlined, size: 44, color: c.textMuted),
                  const SizedBox(height: 10),
                  Text(
                    totalTrades == 0
                        ? 'No trades logged yet'
                        : 'No closed trades for these filters',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    totalTrades == 0
                        ? 'Log your first closed trade to unlock equity curve, drawdown, and breakdowns.'
                        : 'Log closed trades or widen your timeframe/filters to inspect analytics.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.textMuted, fontSize: 13),
                  ),
                  if (totalTrades == 0) ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => context.push('/trades/new'),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Log First Trade'),
                    ),
                  ],
                ],
              ),
            )
          else ...[
            const RepaintBoundary(child: _DailyBars()),
            const SizedBox(height: 16),
            // Overview KPI summary card (Gross vs Net + Charges + W/L/BE).
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Performance',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: report.isInDrawdown
                              ? c.warningSoft
                              : c.profitSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          report.isInDrawdown
                              ? (report.equityCurve.isNotEmpty &&
                                        report.equityCurve.last.drawdownPct > 0
                                    ? '-${AppFormatters.pct(report.equityCurve.last.drawdownPct)} from peak'
                                    : 'Off Peak')
                              : 'At Equity Peak',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: report.isInDrawdown ? c.warning : c.profit,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 4,
                    children: [
                      AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        child: Text(
                          AppFormatters.money(
                            report.netPnl,
                            currency: currency,
                            showSign: true,
                          ),
                          key: ValueKey(report.netPnl),
                          style: tabularStyle(
                            TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: c.pnlColor(report.netPnl),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Net P&L',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Gross ${AppFormatters.money(report.grossPnl, currency: currency, showSign: true)}'
                    '  •  Charges ${AppFormatters.money(report.totalCharges, currency: currency)}'
                    '  •  ${report.tradeCount} closed'
                    '${report.openCount > 0 ? ' (${report.openCount} open)' : ''}',
                    style: tabularStyle(
                      TextStyle(fontSize: 12, color: c.textMuted),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Detailed 2-column KPI grid.
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Win Rate',
                    value: AppFormatters.pct(report.winRatePct),
                    subtext:
                        '${report.winCount}W / ${report.lossCount}L / ${report.breakevenCount}BE',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Profit Factor',
                    value: report.profitFactor.isFinite
                        ? report.profitFactor.toStringAsFixed(2)
                        : '∞',
                    subtext: 'Gross win / loss',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Expectancy',
                    value: AppFormatters.money(
                      report.expectancy,
                      currency: currency,
                      showSign: true,
                    ),
                    valueColor: c.pnlColor(report.expectancy),
                    subtext: report.avgRMultiple == null
                        ? 'Per closed trade'
                        : '${AppFormatters.rMultiple(report.avgRMultiple!)} avg R',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Max Drawdown',
                    value: AppFormatters.money(
                      -report.maxDrawdown,
                      currency: currency,
                      showSign: true,
                    ),
                    valueColor: report.maxDrawdown > 0 ? c.loss : c.textPrimary,
                    subtext: report.maxDrawdownPct > 0
                        ? '${report.maxDrawdownPct.toStringAsFixed(2)}% peak-to-trough'
                        : 'Peak-to-trough',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Avg Win / Loss',
                    value: AppFormatters.money(
                      report.avgWin,
                      currency: currency,
                      showSign: true,
                    ),
                    valueColor: c.profit,
                    subtext:
                        'Avg Loss ${AppFormatters.money(-report.avgLoss, currency: currency)}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Largest Win / Loss',
                    value: AppFormatters.money(
                      report.largestWin,
                      currency: currency,
                      showSign: true,
                    ),
                    valueColor: c.profit,
                    subtext:
                        'Worst ${AppFormatters.money(report.largestLoss, currency: currency, showSign: true)}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Equity Curve & Drawdown Chart.
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Equity & Drawdown',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (report.isInDrawdown) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'DD ${AppFormatters.money(-report.currentDrawdown, currency: currency)}'
                            '${report.recoveryNeededPct > 0 ? ' (+${report.recoveryNeededPct.toStringAsFixed(1)}% to recover)' : ''}',
                            textAlign: TextAlign.right,
                            overflow: TextOverflow.ellipsis,
                            style: tabularStyle(
                              TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: c.loss,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 150,
                    child: RepaintBoundary(
                      child: _CumulativeEquityChart(
                        points: report.chartPoints,
                        colors: c,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'DRAWDOWN',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: c.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 64,
                    child: RepaintBoundary(
                      child: _DrawdownBarChart(
                        points: report.chartPoints,
                        colors: c,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // R-Multiple Distribution Chart.
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'R-Multiple Distribution',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (report.avgRMultiple != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          'Avg ${AppFormatters.rMultiple(report.avgRMultiple!)}',
                          style: tabularStyle(
                            TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: c.pnlColor(report.avgRMultiple!),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 160,
                    child: RepaintBoundary(
                      child: _RDistributionChart(
                        bins: report.rDistribution,
                        colors: c,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Multi-dimension Breakdown Reports.
            ValueListenableBuilder<_BreakdownTab>(
              valueListenable: _activeTab,
              builder: (context, selected, _) {
                final breakdownRows = _rowsForTab(report, selected);
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Performance Breakdowns',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _BreakdownTab.values.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (context, idx) {
                            final tab = _BreakdownTab.values[idx];
                            final active = tab == selected;
                            return Center(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () => _activeTab.value = tab,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active ? c.accent : c.surfaceElevated,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    tab.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: active
                                          ? Theme.of(context).colorScheme.onPrimary
                                          : c.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (breakdownRows.isEmpty)
                        Text(
                          'No data for this breakdown.',
                          style: TextStyle(fontSize: 13, color: c.textMuted),
                        )
                      else
                        _BreakdownList(
                          rows: breakdownRows,
                          colors: c,
                          currency: currency,
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.subtext,
    this.valueColor,
  });

  final String label;
  final String value;
  final String subtext;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: c.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: tabularStyle(
              TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: valueColor ?? c.textPrimary,
              ),
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            style: tabularStyle(TextStyle(fontSize: 11, color: c.textMuted)),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _CumulativeEquityChart extends StatelessWidget {
  const _CumulativeEquityChart({required this.points, required this.colors});

  final List<EquityPoint> points;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();
    final lineColor = points.last.cumulativePnl >= 0
        ? colors.profit
        : colors.loss;
    return LineChart(
      duration: Duration.zero,
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: colors.border, strokeWidth: 1),
        ),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => colors.blurFill,
            tooltipBorder: BorderSide.none,
            tooltipBorderRadius: BorderRadius.circular(999),
            getTooltipItems: (items) {
              return items.map((spot) {
                final idx = spot.spotIndex.clamp(0, points.length - 1);
                final pt = points[idx];
                return LineTooltipItem(
                  '${pt.label} • ${AppFormatters.amount(spot.y, showSign: true)}',
                  tabularStyle(
                    TextStyle(
                      color: colors.pnlColor(spot.y),
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (final p in points)
                FlSpot(p.index.toDouble(), p.cumulativePnl),
            ],
            isCurved: points.length > 4,
            preventCurveOverShooting: true,
            curveSmoothness: 0.3,
            color: lineColor,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: FlDotData(show: points.length <= 4),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  lineColor.withValues(alpha: 0.25),
                  lineColor.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawdownBarChart extends StatelessWidget {
  const _DrawdownBarChart({required this.points, required this.colors});

  final List<EquityPoint> points;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final maxDd = points.fold<double>(
      0,
      (prev, p) => math.max(prev, p.drawdownAmount),
    );
    return BarChart(
      duration: Duration.zero,
      BarChartData(
        maxY: 0,
        minY: maxDd > 0 ? -maxDd * 1.15 : -100,
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => colors.blurFill,
            tooltipBorder: BorderSide.none,
            tooltipBorderRadius: BorderRadius.circular(999),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final idx = group.x.clamp(0, points.length - 1);
              final pt = points[idx];
              return BarTooltipItem(
                '${pt.label} • ${AppFormatters.amount(-pt.drawdownAmount)}',
                tabularStyle(
                  TextStyle(
                    color: colors.loss,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < points.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: -points[i].drawdownAmount,
                  color: colors.loss.withValues(alpha: 0.72),
                  width: points.length > 80
                      ? 1
                      : points.length > 20
                      ? 3
                      : 9,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(3),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RDistributionChart extends StatelessWidget {
  const _RDistributionChart({required this.bins, required this.colors});

  final List<DistributionBin> bins;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final maxCount = bins.fold<int>(0, (prev, b) => math.max(prev, b.count));
    if (maxCount == 0) {
      return Center(
        child: Text(
          'Add Stop Loss values to trades to compute R-Multiples.',
          style: TextStyle(fontSize: 12, color: colors.textMuted),
          textAlign: TextAlign.center,
        ),
      );
    }

    return BarChart(
      duration: Duration.zero,
      BarChartData(
        maxY: maxCount.toDouble() + 1,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: colors.border, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= bins.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    bins[idx].label,
                    style: tabularStyle(
                      TextStyle(fontSize: 10, color: colors.textMuted),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => colors.blurFill,
            tooltipBorder: BorderSide.none,
            tooltipBorderRadius: BorderRadius.circular(12),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final idx = group.x.clamp(0, bins.length - 1);
              final b = bins[idx];
              return BarTooltipItem(
                '${b.label}\n${b.count} trades • ${AppFormatters.amount(b.netPnl, showSign: true)}',
                tabularStyle(
                  TextStyle(
                    color: colors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < bins.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: bins[i].count.toDouble(),
                  color: bins[i].isNegative ? colors.loss : colors.profit,
                  width: 22,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ],
            ),
        ],
        ),
    );
  }
}

class _BreakdownList extends StatelessWidget {
  const _BreakdownList({
    required this.rows,
    required this.colors,
    required this.currency,
  });

  final List<BreakdownRow> rows;
  final AppColors colors;
  final String? currency;

  @override
  Widget build(BuildContext context) {
    final maxAbsPnl = rows.fold<double>(
      1,
      (prev, r) => math.max(prev, r.netPnl.abs()),
    );

    return Column(
      children: [
        for (final row in rows) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      row.label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    AppFormatters.money(
                      row.netPnl,
                      currency: currency,
                      showSign: true,
                    ),
                    style: tabularStyle(
                      TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colors.pnlColor(row.netPnl),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 6,
                  width: double.infinity,
                  color: colors.surfaceElevated,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: (row.netPnl.abs() / maxAbsPnl).clamp(
                      0.04,
                      1.0,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors.pnlColor(row.netPnl),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${row.tradeCount} trades'
                '  •  Win ${AppFormatters.pct(row.winRatePct, decimals: 0)}'
                '  •  PF ${row.profitFactor.isFinite ? row.profitFactor.toStringAsFixed(2) : "∞"}'
                '${row.avgR != null ? '  •  ${AppFormatters.rMultiple(row.avgR!)}' : ''}',
                style: tabularStyle(
                  TextStyle(fontSize: 11, color: colors.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

final _dailyResults = Provider.autoDispose((ref) {
  final totals = <DateTime, double>{};
  for (final trade in ref.watch(filteredDashboardTradesProvider)) {
    for (final slice in trade.byExitDay) {
      if (slice.status != TradeStatus.closed) continue;
      final day = DateUtils.dateOnly((slice.exitAt ?? slice.entryAt).toLocal());
      totals[day] = (totals[day] ?? 0) + slice.netPnl;
    }
  }
  final days = totals.keys.toList()..sort();
  return days
      .skip(math.max(0, days.length - 30))
      .map((day) => MapEntry(day, totals[day]!))
      .toList();
});

class _DailyBars extends ConsumerWidget {
  const _DailyBars();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(_dailyResults);
    if (days.isEmpty) return const SizedBox.shrink();
    final currency = ref.watch(activeCurrencyProvider);
    final c = context.colors;
    final peak = days.fold<double>(0, (v, d) => math.max(v, d.value.abs()));
    Widget bar(MapEntry<DateTime, double> day) {
      final value = day.value;
      final height = peak == 0
          ? 0.0
          : (54 * value.abs() / peak).clamp(0.0, 54.0);
      final topMargin = value > 0 ? math.max(0.0, 54.0 - height) : 54.0;
      final bottomMargin = value < 0 ? math.max(0.0, 54.0 - height) : 54.0;
      final label =
          '${AppFormatters.shortDate(day.key)} · ${AppFormatters.amount(value, showSign: true)}';
      return Expanded(
        child: Tooltip(
          message: label,
          triggerMode: TooltipTriggerMode.tap,
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 24),
              margin: EdgeInsets.fromLTRB(1, topMargin, 1, bottomMargin),
              height: math.max(2.0, height),
              decoration: BoxDecoration(
                color: value == 0 ? c.textMuted : c.pnlColor(value),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Daily P&L',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (days.length == 1)
                Text(
                  AppFormatters.money(
                    days.first.value,
                    currency: currency,
                    showSign: true,
                  ),
                  style: tabularStyle(
                    TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.pnlColor(days.first.value),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 112,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Divider(color: c.border),
                Row(children: days.map(bar).toList()),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              Text(AppFormatters.shortDate(days.first.key)),
              if (days.length > 1)
                Text('– ${AppFormatters.shortDate(days.last.key)}'),
            ],
          ),
        ],
      ),
    );
  }
}
