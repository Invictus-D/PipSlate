import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/trade_math.dart';
import '../../core/widgets/app_card.dart';
import '../analytics/application/analytics_controller.dart';
import '../analytics/domain/analytics_engine.dart';
import '../analytics/widgets/dashboard_filter_bar.dart';
import '../risk/application/risk_controller.dart';
import '../risk/widgets/risk_alert_banner.dart';
import '../settings/theme_controller.dart';
import '../trades/domain/trade_models.dart';

/// Live Dashboard wired to the Phase 3 [analyticsReportProvider] & shared
/// global filter bar (timeframe, account, market, tag, strategy).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    final filteredTrades = ref.watch(filteredDashboardTradesProvider);
    final report = ref.watch(analyticsReportProvider);
    final recentTrades = filteredTrades.take(4).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              sliver: SliverList.list(
                children: [
                  // Top Header with frosted account switcher BlurPill + theme toggle.
                  Row(
                    children: [
                      Text(
                        'Journal',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: GlobalAccountPill(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        tooltip: isDark
                            ? 'Switch to Light Mode'
                            : 'Switch to Dark Mode',
                        style: IconButton.styleFrom(
                          side: BorderSide(color: c.border),
                          backgroundColor: c.surface,
                        ),
                        onPressed: () =>
                            ref.read(themeModeProvider.notifier).toggle(),
                        icon: Icon(
                          isDark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          size: 18,
                          color: c.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Global synced filter bar (7D | 30D | MTD | YTD | ALL + More).
                  const GlobalAnalyticsFilterBar(),
                  const SizedBox(height: 12),

                  // Phase 6 Daily Loss Limit / Max Trades alert banner.
                  Consumer(
                    builder: (context, ref, _) {
                      final status = ref.watch(activeAccountRiskStatusProvider);
                      if (status == null || status.level.name == 'safe') {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: RiskAlertBanner(
                          status: status,
                          onTap: () => context.push('/accounts'),
                        ),
                      );
                    },
                  ),

                  // Hero Net P&L + Equity Curve Card.
                  AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'NET P&L',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.9,
                                color: c.textMuted,
                              ),
                            ),
                            const Spacer(),
                            if (report.avgRMultiple != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: c.pnlSoftColor(report.avgRMultiple!),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${AppFormatters.rMultiple(report.avgRMultiple!)} avg',
                                  style: tabularStyle(
                                    TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: c.pnlColor(report.avgRMultiple!),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppFormatters.amount(report.netPnl, showSign: true),
                          style: tabularStyle(
                            TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              color: c.pnlColor(report.netPnl),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Gross ${AppFormatters.amount(report.grossPnl, showSign: true)}'
                          '  •  Fees ${AppFormatters.amount(report.totalCharges)}'
                          '  •  ${report.tradeCount} Closed',
                          style: tabularStyle(
                            TextStyle(fontSize: 12, color: c.textMuted),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 150,
                          child: report.equityCurve.length > 1
                              ? _EquityChart(
                                  points: report.chartPoints,
                                  colors: c,
                                )
                              : Center(
                                  child: Text(
                                    'Log closed trades to build your equity curve',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.textMuted,
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2x2 KPI Grid.
                  Row(
                    children: [
                      Expanded(
                        child: _KpiTile(
                          label: 'Win Rate',
                          value: AppFormatters.pct(report.winRatePct),
                          subtext:
                              '${report.winCount}W / ${report.lossCount}L'
                              '${report.breakevenCount > 0 ? ' / ${report.breakevenCount}BE' : ''}',
                          valueColor: c.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _KpiTile(
                          label: 'Profit Factor',
                          value: report.profitFactor.isFinite
                              ? report.profitFactor.toStringAsFixed(2)
                              : '∞',
                          subtext: 'Gross win / loss',
                          valueColor: c.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _KpiTile(
                          label: 'Expectancy',
                          value: AppFormatters.amount(
                            report.expectancy,
                            showSign: true,
                          ),
                          subtext: report.avgRMultiple == null
                              ? 'Per trade'
                              : '${AppFormatters.rMultiple(report.avgRMultiple!)} per trade',
                          valueColor: c.pnlColor(report.expectancy),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _KpiTile(
                          label: 'Max Drawdown',
                          value: AppFormatters.amount(
                            -report.maxDrawdown,
                            showSign: true,
                          ),
                          subtext: report.maxDrawdownPct > 0
                              ? '${report.maxDrawdownPct.toStringAsFixed(2)}% peak-to-trough'
                              : 'Peak to trough',
                          valueColor: report.maxDrawdown > 0
                              ? c.loss
                              : c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Full Analytics CTA card.
                  AppCard(
                    onTap: () => context.push('/analytics'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.analytics_outlined,
                          size: 20,
                          color: c.accent,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Full Analytics & Breakdowns',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Drawdown curve, R-distribution, Day/Hour/Setup/Symbol',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: c.textMuted),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Recent Trades section.
                  Row(
                    children: [
                      Text(
                        'Recent Trades',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => context.go('/trades'),
                        child: Text(
                          'View All →',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (recentTrades.isEmpty)
                    AppCard(
                      child: Row(
                        children: [
                          Icon(Icons.add_chart_rounded, color: c.textMuted),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'No trades match current filters.',
                              style: TextStyle(color: c.textMuted),
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.push('/trades/new'),
                            child: const Text('+ Log'),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final trade in recentTrades) ...[
                      _TradeRowCard(
                        trade: trade,
                        onTap: () => context.push('/trades/${trade.id}'),
                      ),
                      const SizedBox(height: 10),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EquityChart extends StatelessWidget {
  const _EquityChart({required this.points, required this.colors});

  final List<EquityPoint> points;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final spots = [
      for (final p in points) FlSpot(p.index.toDouble(), p.cumulativePnl),
    ];
    final lineColor = points.last.cumulativePnl >= 0
        ? colors.profit
        : colors.loss;

    return LineChart(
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
            tooltipBorder: BorderSide(color: colors.blurBorder),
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
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.32,
            color: lineColor,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  lineColor.withValues(alpha: 0.28),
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

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.subtext,
    required this.valueColor,
  });

  final String label;
  final String value;
  final String subtext;
  final Color valueColor;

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
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            style: TextStyle(fontSize: 11, color: c.textMuted),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _TradeRowCard extends StatelessWidget {
  const _TradeRowCard({required this.trade, required this.onTap});

  final TradeRecord trade;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isLong = trade.direction == TradeDirection.long;
    final dirColor = isLong ? c.profit : c.loss;
    final dirSoft = isLong ? c.profitSoft : c.lossSoft;
    final net = trade.netPnl;
    final r = trade.rMultiple;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 14,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: dirSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isLong ? 'LONG' : 'SHORT',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: dirColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trade.symbol,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${AppFormatters.shortDate(trade.entryAt)} • ${trade.quantitySummary}'
                  '${trade.setup != null ? ' • ${trade.setup}' : ''}',
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppFormatters.amount(net, showSign: true),
                style: tabularStyle(
                  TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.pnlColor(net),
                  ),
                ),
              ),
              if (r != null) ...[
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.pnlSoftColor(r),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    AppFormatters.rMultiple(r),
                    style: tabularStyle(
                      TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: c.pnlColor(r),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
