import '../../core/widgets/floating_nav_dock.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/trade_math.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/blur_pill.dart';
import '../analytics/application/analytics_controller.dart';
import '../analytics/domain/analytics_engine.dart';
import '../analytics/widgets/dashboard_filter_bar.dart';
import '../risk/application/risk_controller.dart';
import '../risk/widgets/risk_alert_banner.dart';
import '../calendar/application/calendar_controller.dart';
import '../calendar/domain/calendar_models.dart';
import '../settings/profile_controller.dart';
import '../settings/reminders_controller.dart';
import '../settings/theme_controller.dart';
import '../trades/application/trades_controller.dart';
import '../trades/domain/trade_models.dart';

/// Live Dashboard wired to the Phase 3 [analyticsReportProvider] & shared
/// global filter bar (timeframe, account, market, tag, strategy).
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final ValueNotifier<bool> _showAddTrade = ValueNotifier<bool>(true);

  @override
  void dispose() {
    _showAddTrade.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification is ScrollMetricsNotification) {
      if ((notification.metrics.pixels <= 8 ||
              notification.metrics.maxScrollExtent <= 0) &&
          !_showAddTrade.value) {
        _showAddTrade.value = true;
      }
      return false;
    }
    if (notification is ScrollUpdateNotification) {
      final pixels = notification.metrics.pixels;
      final delta = notification.scrollDelta ?? 0;
      if (pixels <= 8) {
        if (!_showAddTrade.value) _showAddTrade.value = true;
      } else if (delta > 2 && _showAddTrade.value) {
        _showAddTrade.value = false;
      } else if (delta < -2 && !_showAddTrade.value) {
        _showAddTrade.value = true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelHeight = MediaQuery.textScalerOf(
      context,
    ).scale(10.5).clamp(10.5, 19.0);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final overview = ref.watch(overviewReportProvider);
    final report = overview.isLoading ? null : overview.value;
    final recent = ref.watch(filteredDashboardTradesProvider).take(4);
    final id = ref.watch(reportingAccountProvider);
    final scope = ref.watch(activeAccountSummariesProvider);
    final summaries = scope
        .where(
          (s) => id == null
              ? s.account.currency == scope.firstOrNull?.account.currency
              : s.account.id == id,
        )
        .toList();
    final currency = summaries.firstOrNull?.account.currency ?? '';
    final balance = summaries.fold<double>(0, (v, s) => v + s.liveEquity);
    final pnl = summaries.fold<double>(0, (v, s) => v + s.todayPnl);
    final count = summaries.fold<int>(0, (v, s) => v + s.todayTradeCount);
    final limit = summaries.length == 1
        ? summaries.first.account.maxTradesPerDay
        : null;
    final now = ref.watch(journalDayProvider);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final todayRows = ref.watch(calendarDayTradesProvider(CalendarEngine.dateKey(now))).toList()
      ..sort((a, b) => (b.exitAt ?? b.entryAt).compareTo(a.exitAt ?? a.entryAt));
    final previous = ref.watch(calendarDayTradesProvider(CalendarEngine.dateKey(yesterday)))
      .where((t) => t.status == TradeStatus.closed).toList();
    String money(double amount, {bool sign = true}) {
      if (currency.toUpperCase() == 'INR') {
        return AppFormatters.inr(amount, showSign: sign, decimals: 2);
      }
      if (currency.isEmpty) {
        return AppFormatters.amount(amount, showSign: sign);
      }
      return AppFormatters.money(amount, currency: currency, showSign: sign);
    }

    final hasTradesError = ref.watch(
      allTradesStreamProvider.select((v) => v.hasError),
    );
    final ready =
        ref.watch(allTradesStreamProvider.select((v) => v.hasValue)) &&
        ref.watch(accountTransactionsStreamProvider.select((v) => v.hasValue)) &&
        summaries.isNotEmpty;
    return Scaffold(
      body: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: SafeArea(
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      14,
                      16,
                      dockInset(context) + 84,
                    ),
                    sliver: SliverList.list(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Consumer(
                              builder: (context, ref, _) {
                                final profile = ref.watch(traderProfileProvider);
                                final pillBg = isDark
                                    ? (c.background == Colors.black
                                          ? c.surface
                                          : const Color(0xFF171A21))
                                    : c.surface;
                                final pillBorder = isDark
                                    ? c.border.withValues(alpha: 0.9)
                                    : c.border;
                                return Tooltip(
                                  message: profile.displayName,
                                  child: BlurPill(
                                    sigma: 0,
                                    elevated: true,
                                    showBorder: true,
                                    backgroundColor: pillBg,
                                    borderColor: pillBorder,
                                    padding: EdgeInsets.zero,
                                    onTap: () => context.push('/cloud'),
                                    child: SizedBox(
                                      width: 42,
                                      height: 42,
                                      child: profile.hasAvatarFile
                                          ? Image.file(
                                              File(profile.avatarPath!),
                                              fit: BoxFit.cover,
                                              cacheWidth: 132,
                                              cacheHeight: 132,
                                              errorBuilder: (_, _, _) => Icon(
                                                Icons.person_rounded,
                                                color: c.textPrimary,
                                              ),
                                            )
                                          : Icon(
                                              Icons.person_rounded,
                                              color: c.textPrimary,
                                            ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            const Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Center(child: GlobalAccountPill()),
                              ),
                            ),
                            Tooltip(
                              message: 'Tools & settings',
                              child: BlurPill(
                                sigma: 0,
                                elevated: true,
                                showBorder: true,
                                backgroundColor: isDark
                                    ? (c.background == Colors.black
                                          ? c.surface
                                          : const Color(0xFF171A21))
                                    : c.surface,
                                borderColor: isDark
                                    ? c.border.withValues(alpha: 0.9)
                                    : c.border,
                                padding: EdgeInsets.zero,
                                onTap: () => context.push('/more'),
                                child: SizedBox(
                                  width: 42,
                                  height: 42,
                                  child: Icon(
                                    Icons.settings_rounded,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (hasTradesError)
                          const Text('Could not load trade history')
                        else if (!ready)
                          const Center(
                            child: Text('Account balance unavailable'),
                          )
                        else ...[
                          Consumer(
                            builder: (context, ref, _) {
                              final reduceMotion =
                                  MediaQuery.disableAnimationsOf(context);
                              final hideBalances = ref.watch(
                                hideBalancesProvider,
                              );
                              final mixed =
                                  ref.watch(hasMixedCurrenciesProvider) &&
                                  ref.watch(
                                        dashboardFilterProvider.select(
                                          (f) => f.accountId,
                                        ),
                                      ) ==
                                      null;
                              final balText = hideBalances
                                  ? '••••••'
                                  : money(balance, sign: false);
                              final pnlText = hideBalances
                                  ? '•••• today'
                                  : '${money(pnl)} today';
                              return Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: AnimatedSwitcher(
                                            duration: reduceMotion
                                                ? Duration.zero
                                                : const Duration(
                                                    milliseconds: 180,
                                                  ),
                                            child: Text(
                                              balText,
                                              key: ValueKey(balText),
                                              style: tabularStyle(
                                                TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 42,
                                                  letterSpacing: -1.4,
                                                  color: c.textPrimary,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        tooltip: hideBalances
                                            ? 'Show balances'
                                            : 'Hide balances',
                                        onPressed: () => ref
                                            .read(hideBalancesProvider.notifier)
                                            .toggle(),
                                        icon: Icon(
                                          hideBalances
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          size: 20,
                                          color: c.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Center(
                                    child: AnimatedSwitcher(
                                      duration: reduceMotion
                                          ? Duration.zero
                                          : const Duration(milliseconds: 180),
                                      child: Text(
                                        pnlText,
                                        key: ValueKey(pnlText),
                                        style: tabularStyle(
                                          TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 18,
                                            color: hideBalances
                                                ? c.textMuted
                                                : c.pnlColor(pnl),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (mixed) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.warningSoft,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        'Mixed currencies — showing $currency only',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: c.warning,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                        ],
                        const SizedBox(height: 12),
                        if (overview.hasError)
                          const Text('Could not load trade history')
                        else if (report == null)
                          const SizedBox(
                            height: 148,
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (report.equityCurve.length > 1)
                          SizedBox(
                            height: 148,
                            child: RepaintBoundary(
                              child: _EquityChart(
                                points: report.chartPoints,
                                colors: c,
                              ),
                            ),
                          )
                        else
                          AppCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 22,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.show_chart_rounded,
                                  size: 18,
                                  color: c.textMuted,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Close a trade to start your chart',
                                    style: TextStyle(
                                      color: c.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 12),
                        const GlobalAnalyticsFilterBar(),
                        const SizedBox(height: 12),
                        // Phase 6 Daily Loss Limit / Max Trades alert banner.
                        Consumer(
                          builder: (context, ref, _) {
                            final status = ref.watch(
                              activeAccountRiskStatusProvider,
                            );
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
                        Consumer(
                          builder: (context, ref, _) {
                            final reminders = ref.watch(remindersProvider);
                            final afterDailyTime =
                                now.hour > reminders.dailyHour ||
                                (now.hour == reminders.dailyHour &&
                                    now.minute >= reminders.dailyMinute);
                            final dailyDue =
                                reminders.dailyEnabled &&
                                afterDailyTime &&
                                todayRows.isEmpty;
                            final weeklyDue =
                                reminders.weeklyEnabled &&
                                now.weekday == reminders.weeklyWeekday;
                            if (!dailyDue && !weeklyDue) {
                              return const SizedBox.shrink();
                            }
                            final label = dailyDue
                                ? 'No trade logged today — tap to log'
                                : 'Weekly review due today — tap to open Calendar';
                            final route = dailyDue ? '/trades/new' : '/calendar';
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: AppCard(
                                onTap: () => context.push(route),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.notifications_active_outlined,
                                      size: 18,
                                      color: c.accent,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        label,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 18,
                                      color: c.textMuted,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Activity',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                  Text(
                                    limit == null
                                        ? '$count trades today'
                                        : '$count of $limit trades',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: c.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                              ),
                              onPressed: () => context.go('/trades'),
                              child: const Text('View all trades'),
                            ),
                          ],
                        ),
                        if (todayRows.isEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(0, 10, 0, 14),
                            child: Text(
                              'No trades today',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                        if (todayRows.isNotEmpty)
                          AppCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            child: Column(
                              children: [
                                for (final (idx, t)
                                    in todayRows.take(4).indexed) ...[
                                  if (idx > 0)
                                    Divider(height: 1, color: c.border),
                                  InkWell(
                                    onTap: () => context.push('/trades/${t.id}'),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  t.symbol,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${t.direction == TradeDirection.long ? 'Buy' : 'Sell'} • ${t.status == TradeStatus.open ? 'Open' : TimeOfDay.fromDateTime((t.exitAt ?? t.entryAt).toLocal()).format(context)}',
                                                  style: tabularStyle(
                                                    TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color:
                                                          t.direction ==
                                                              TradeDirection
                                                                  .long
                                                          ? c.profit
                                                          : c.loss,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            t.status == TradeStatus.open
                                                ? 'Open'
                                                : money(t.netPnl),
                                            style: tabularStyle(
                                              TextStyle(
                                                fontSize: 14,
                                                color:
                                                    t.status == TradeStatus.open
                                                    ? c.accent
                                                    : c.pnlColor(t.netPnl),
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        const Divider(height: 24),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            'Yesterday',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          subtitle: Text(
                            '${previous.length} realized trades',
                            style: TextStyle(fontSize: 12.5, color: c.textMuted),
                          ),
                          onTap: () => context.push(
                            '/calendar/day/${CalendarEngine.dateKey(yesterday)}',
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: c.textMuted,
                          ),
                        ),
                        for (final label in ['Net P&L', 'Wins', 'Losses'])
                          Builder(
                            builder: (context) {
                              final group = previous.where(
                                (t) => label == 'Wins'
                                    ? t.netPnl > 0
                                    : label == 'Losses'
                                    ? t.netPnl < 0
                                    : true,
                              );
                              final total = group.fold<double>(
                                0,
                                (v, t) => v + t.netPnl,
                              );
                              final icon = label == 'Wins'
                                  ? Icons.trending_up_rounded
                                  : label == 'Losses'
                                  ? Icons.trending_down_rounded
                                  : Icons.show_chart_rounded;
                              final badgeBg = label == 'Wins'
                                  ? c.profitSoft
                                  : label == 'Losses'
                                  ? c.lossSoft
                                  : c.pnlSoftColor(total);
                              final badgeFg = label == 'Wins'
                                  ? c.profit
                                  : label == 'Losses'
                                  ? c.loss
                                  : c.pnlColor(total);
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                leading: CircleAvatar(
                                  radius: 18,
                                  backgroundColor: badgeBg,
                                  child: Icon(icon, size: 18, color: badgeFg),
                                ),
                                title: Text(
                                  label,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                trailing: Text(
                                  money(total),
                                  style: tabularStyle(
                                    TextStyle(
                                      fontSize: 15,
                                      color: c.pnlColor(total),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  if (report != null) ...[
                          const Divider(height: 24),
                          Text(
                            'Filtered performance',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            report.tradeCount == 0
                                ? '0 closed trades in selected period'
                                : 'Net ${money(report.netPnl)} · Gross ${money(report.grossPnl)} · Fees ${money(report.totalCharges, sign: false)} · ${report.tradeCount} closed',
                            style: tabularStyle(
                              TextStyle(fontSize: 12.5, color: c.textMuted),
                            ),
                          ),
                    if (report.avgRMultiple != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          'Average ${AppFormatters.rMultiple(report.avgRMultiple!)}',
                          style: tabularStyle(
                            TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: c.pnlColor(report.avgRMultiple!),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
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
                            value: money(report.expectancy),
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
                            value: money(-report.maxDrawdown),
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

                  ],
                  // Full Analytics CTA card.
                  AppCard(
                    onTap: () => context.go('/analytics'),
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
                  if (recent.any(
                    (t) => !todayRows.take(4).any((d) => d.id == t.id),
                  )) ...[
                    Text(
                      'Recent trades · filtered',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    for (final trade in recent.where(
                      (t) => !todayRows.take(4).any((d) => d.id == t.id),
                    ))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: () => context.push('/trades/${trade.id}'),
                        title: Text(trade.symbol),
                        subtitle: Text(
                          '${trade.status.label} · ${AppFormatters.shortDate((trade.exitAt ?? trade.entryAt).toLocal())}',
                        ),
                        trailing: trade.status == TradeStatus.open &&
                                trade.totalExitQty <= 0
                            ? Text(
                                'Open',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: c.accent,
                                ),
                              )
                            : Text(
                                money(trade.netPnl),
                                style: tabularStyle(
                                  TextStyle(color: c.pnlColor(trade.netPnl)),
                                ),
                              ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
          Positioned(
            right: 16,
            bottom: MediaQuery.viewPaddingOf(context).bottom + 66 + labelHeight,
            child: ValueListenableBuilder<bool>(
              valueListenable: _showAddTrade,
              builder: (context, showAddTrade, child) => IgnorePointer(
                ignoring: !showAddTrade,
                child: AnimatedSlide(
                  offset: showAddTrade ? Offset.zero : const Offset(0, 0.35),
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: AnimatedScale(
                    scale: showAddTrade ? 1 : 0,
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    child: child,
                  ),
                ),
              ),
              child: RepaintBoundary(
                child: Semantics(
                  label: 'Add Trade',
                  button: true,
                  child: Tooltip(
                    message: 'Add Trade',
                    child: BlurPill(
                      sigma: 0,
                      elevated: true,
                      showBorder: true,
                      backgroundColor: isDark
                          ? (c.background == Colors.black
                                ? c.surface
                                : const Color(0xFF171A21))
                          : c.surface,
                      borderColor: isDark
                          ? c.border.withValues(alpha: 0.9)
                          : c.border,
                      padding: EdgeInsets.zero,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        context.push('/trades/new');
                      },
                      child: SizedBox(
                        width: 50,
                        height: 50,
                        child: Center(
                          child: _CustomPlusIcon(color: c.accent, size: 22),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomPlusIcon extends StatelessWidget {
  const _CustomPlusIcon({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _CustomPlusPainter(color: color),
    );
  }
}

class _CustomPlusPainter extends CustomPainter {
  const _CustomPlusPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;
    canvas.drawLine(Offset(cx - r, cy), Offset(cx + r, cy), paint);
    canvas.drawLine(Offset(cx, cy - r), Offset(cx, cy + r), paint);
  }

  @override
  bool shouldRepaint(_CustomPlusPainter oldDelegate) =>
      oldDelegate.color != color;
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
    final latestPnl = points.isEmpty ? 0.0 : points.last.cumulativePnl;
    final lineColor = latestPnl < 0 ? colors.loss : colors.profit;
    return LineChart(
      duration: Duration.zero,
      LineChartData(
        gridData: const FlGridData(show: false),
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
            spots: spots,
            isCurved: points.length > 4,
            curveSmoothness: 0.25,
            preventCurveOverShooting: true,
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
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: tabularStyle(
                TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                ),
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
