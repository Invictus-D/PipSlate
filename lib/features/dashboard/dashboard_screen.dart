import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/seed/demo_seed_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/trade_math.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/blur_pill.dart';
import '../settings/theme_controller.dart';

/// Phase 0 Dashboard shell showcasing the locked `1+2 Combo`:
/// Dark Fintech Terminal (default) + Minimalist Light Journal (toggle)
/// with selective frosted Blur Pills and demo Indian F&O / Equity trades.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  static const _timeframes = ['7D', '30D', 'MTD', 'YTD'];

  int _selectedTimeframeIndex = 1;
  String _selectedAccount = 'F&O Main';

  void _cycleAccount() {
    final options = DemoSeedData.accounts;
    final idx = options.indexOf(_selectedAccount);
    setState(() {
      _selectedAccount = options[(idx + 1) % options.length];
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    final metrics = DemoSeedData.metrics();
    final equity = DemoSeedData.equitySeries();
    final recentTrades = DemoSeedData.trades.reversed.take(4).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
              sliver: SliverList.list(
                children: [
                  // Top Header with frosted account switcher BlurPill + theme toggle.
                  Row(
                    children: [
                      Text(
                        'Journal',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const Spacer(),
                      BlurPill(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        onTap: _cycleAccount,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selectedAccount,
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: c.textSecondary,
                            ),
                          ],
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
                  const SizedBox(height: 16),

                  // Timeframe selector pills (solid selected accent, subtle unselected).
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _timeframes.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final active = index == _selectedTimeframeIndex;
                        return InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () =>
                              setState(() => _selectedTimeframeIndex = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: active ? c.accent : c.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: active ? c.accent : c.border,
                              ),
                            ),
                            child: Text(
                              _timeframes[index],
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: active ? Colors.white : c.textSecondary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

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
                            if (metrics.avgRMultiple != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: c.pnlSoftColor(metrics.avgRMultiple!),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${AppFormatters.rMultiple(metrics.avgRMultiple!)} avg',
                                  style: tabularStyle(
                                    TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: c.pnlColor(metrics.avgRMultiple!),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppFormatters.inr(metrics.netPnl, showSign: true),
                          style: tabularStyle(
                            TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              color: c.pnlColor(metrics.netPnl),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${metrics.tradeCount} demo trades  •  Charges ${AppFormatters.inr(metrics.totalCharges)}',
                          style: tabularStyle(
                            TextStyle(fontSize: 12, color: c.textMuted),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 150,
                          child: _EquityChart(series: equity, colors: c),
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
                          value: AppFormatters.pct(metrics.winRatePct),
                          subtext:
                              '${metrics.winCount}W / ${metrics.lossCount}L',
                          valueColor: c.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _KpiTile(
                          label: 'Profit Factor',
                          value: metrics.profitFactor.isFinite
                              ? metrics.profitFactor.toStringAsFixed(2)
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
                          value: AppFormatters.inr(
                            metrics.expectancy,
                            showSign: true,
                          ),
                          subtext: 'Per trade',
                          valueColor: c.pnlColor(metrics.expectancy),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _KpiTile(
                          label: 'Max Drawdown',
                          value: AppFormatters.inr(
                            -metrics.maxDrawdown,
                            showSign: true,
                          ),
                          subtext: 'Peak to trough',
                          valueColor: metrics.maxDrawdown > 0
                              ? c.loss
                              : c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Recent Trades section.
                  Row(
                    children: [
                      Text(
                        'Recent Trades',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      Text(
                        'Demo Dataset',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final trade in recentTrades) ...[
                    _TradeRowCard(trade: trade),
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
  const _EquityChart({required this.series, required this.colors});

  final List<double> series;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final spots = [
      for (var i = 0; i < series.length; i++) FlSpot(i.toDouble(), series[i]),
    ];
    final lineColor = series.last >= 0 ? colors.profit : colors.loss;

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
            tooltipRoundedRadius: 999,
            getTooltipItems: (items) {
              return items.map((spot) {
                return LineTooltipItem(
                  AppFormatters.inr(spot.y, showSign: true),
                  tabularStyle(
                    TextStyle(
                      color: colors.pnlColor(spot.y),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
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
          Text(subtext, style: TextStyle(fontSize: 11, color: c.textMuted)),
        ],
      ),
    );
  }
}

class _TradeRowCard extends StatelessWidget {
  const _TradeRowCard({required this.trade});

  final DemoTrade trade;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isLong = trade.direction == TradeDirection.long;
    final dirColor = isLong ? c.profit : c.loss;
    final dirSoft = isLong ? c.profitSoft : c.lossSoft;
    final net = trade.netPnl;
    final r = trade.rMultiple;

    return AppCard(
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
                  '${trade.dateLabel} • ${trade.quantityLabel} • ${trade.setup}',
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
                AppFormatters.inr(net, showSign: true),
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
