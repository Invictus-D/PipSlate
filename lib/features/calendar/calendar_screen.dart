import '../../core/widgets/floating_nav_dock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/blur_pill.dart';
import '../analytics/application/analytics_controller.dart';
import '../analytics/widgets/dashboard_filter_bar.dart';
import '../trades/application/trades_controller.dart';
import 'application/calendar_controller.dart';
import 'domain/calendar_models.dart';

/// Phase 4 Monthly P&L Heatmap Calendar tab:
/// - Frosted Blur Pill month/year switcher (`< Dec 2026 >`)
/// - Intensity-scaled Green/Red/Neutral day cells with trade count & review dot
/// - Rightmost weekly summary column (`Wk`) linking to Weekly Review Journal
/// - Tap any day cell to inspect that day's trades & Daily Review Journal
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _dayHeaders = ['M', 'T', 'W', 'T', 'F', 'S', 'S', 'Wk'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final activeMonth = ref.watch(calendarMonthProvider);
    final monthNotifier = ref.read(calendarMonthProvider.notifier);
    final summary = ref.watch(monthCalendarSummaryProvider);
    final todayKey = CalendarEngine.dateKey(ref.watch(journalDayProvider));
    final monthKey = ValueKey('${activeMonth.year}-${activeMonth.month}');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
        bottom: const JournalSwitch(calendar: true),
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
      body: ListView(
        scrollCacheExtent: const ScrollCacheExtent.pixels(600),
        padding: EdgeInsets.fromLTRB(16, 6, 16, dockInset(context)),
        children: [
          // Smoked-glass month/year switcher + Today button (no inline blur).
          Row(
            children: [
              Flexible(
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
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SizedBox(
                    height: 36,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Previous month',
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            monthNotifier.prevMonth();
                          },
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            size: 20,
                          ),
                        ),
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: AnimatedSwitcher(
                                duration: reduceMotion
                                    ? Duration.zero
                                    : const Duration(milliseconds: 180),
                                child: Text(
                                  '${_months[activeMonth.month - 1]} ${activeMonth.year}',
                                  key: monthKey,
                                  style: tabularStyle(
                                    TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Next month',
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            monthNotifier.nextMonth();
                          },
                          icon: const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              BlurPill(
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
                padding: const EdgeInsets.symmetric(horizontal: 14),
                onTap: () {
                  HapticFeedback.selectionClick();
                  monthNotifier.jumpToToday();
                },
                child: SizedBox(
                  height: 36,
                  child: Center(
                    child: Text(
                      'Today',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Monthly summary KPI strip.
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MONTH P&L',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: c.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AnimatedSwitcher(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            AppFormatters.money(
                              summary.netPnl,
                              currency: ref.watch(activeCurrencyProvider),
                              showSign: true,
                            ),
                            maxLines: 1,
                            key: ValueKey(
                              '${activeMonth.year}-${activeMonth.month}-${summary.netPnl}',
                            ),
                            style: tabularStyle(
                              TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: c.pnlColor(summary.netPnl),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _MiniBadge(
                  label: 'Win Days',
                  value: '${summary.greenDays}',
                  color: c.profit,
                ),
                const SizedBox(width: 10),
                _MiniBadge(
                  label: 'Loss Days',
                  value: '${summary.redDays}',
                  color: c.loss,
                ),
                const SizedBox(width: 10),
                _MiniBadge(
                  label: 'Trades',
                  value: '${summary.totalTrades}',
                  color: c.textPrimary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Heatmap calendar grid card.
          AppCard(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
            child: Column(
              children: [
                // Weekday + Wk header row.
                Row(
                  children: [
                    for (var i = 0; i < _dayHeaders.length; i++)
                      Expanded(
                        flex: i == 7 ? 13 : 10,
                        child: Center(
                          child: Text(
                            _dayHeaders[i],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: i == 7 ? c.accent : c.textMuted,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                // Week rows with smooth month transition.
                AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.03),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: monthKey,
                    children: [
                      for (final week in summary.weeks) ...[
                        Row(
                          children: [
                            for (final day in week.days)
                              Expanded(
                                flex: 10,
                                child: Padding(
                                  padding: const EdgeInsets.all(2),
                                  child: _DayCell(
                                    day: day,
                                    isToday: day.dateKey == todayKey,
                                    onTap: () => context.push(
                                      '/calendar/day/${day.dateKey}',
                                    ),
                                  ),
                                ),
                              ),
                            Expanded(
                              flex: 13,
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: _WeekSummaryCell(
                                  week: week,
                                  onTap: () => context.push(
                                    '/calendar/week/${week.weekKey}',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Compact legend & hint.
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    _LegendDot(color: c.loss, label: 'Loss'),
                    _LegendDot(color: c.profit, label: 'Profit'),
                    _LegendDot(color: c.accent, label: 'Review'),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Tap day or Wk',
                style: TextStyle(fontSize: 11, color: c.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.onTap,
  });

  final DayPerformance day;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    Color bg = c.surfaceElevated.withValues(
      alpha: day.inCurrentMonth ? 0.65 : 0.25,
    );
    if (day.hasTrades && day.netPnl != 0) {
      final base = day.netPnl > 0 ? c.profit : c.loss;
      final alpha =
          (0.16 + day.intensity * 0.34) * (day.inCurrentMonth ? 1.0 : 0.45);
      bg = base.withValues(alpha: alpha);
    } else if (isToday) {
      bg = c.accentSoft;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${day.date.day}',
                    style: tabularStyle(
                      TextStyle(
                        fontSize: 10,
                        fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                        color: day.inCurrentMonth
                            ? (isToday ? c.accent : c.textSecondary)
                            : c.textMuted.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                  if (day.hasReview) ...[
                    const SizedBox(width: 2),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: c.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 6),
            if (day.hasTrades) ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  CalendarEngine.compactPnl(day.netPnl),
                  style: tabularStyle(
                    TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: day.inCurrentMonth ? c.textPrimary : c.textMuted,
                    ),
                  ),
                ),
              ),
              Text(
                '${day.tradeCount}T',
                style: tabularStyle(TextStyle(fontSize: 8, color: c.textMuted)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WeekSummaryCell extends StatelessWidget {
  const _WeekSummaryCell({required this.week, required this.onTap});

  final CalendarWeekRow week;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasTrades = week.weeklyTradeCount > 0;
    final bg = !hasTrades
        ? (week.hasWeeklyReview
              ? c.accentSoft
              : c.surfaceElevated.withValues(alpha: 0.4))
        : (week.weeklyPnl > 0
              ? c.profitSoft
              : week.weeklyPnl < 0
              ? c.lossSoft
              : c.surfaceElevated);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (hasTrades) ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  CalendarEngine.compactPnl(week.weeklyPnl),
                  style: tabularStyle(
                    TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: c.pnlColor(week.weeklyPnl),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                '${week.weeklyTradeCount}T',
                style: tabularStyle(TextStyle(fontSize: 8, color: c.textMuted)),
              ),
            ] else if (week.hasWeeklyReview)
              Icon(Icons.edit_note_rounded, size: 14, color: c.accent)
            else
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: c.textMuted.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: c.textMuted)),
        Text(
          value,
          style: tabularStyle(
            TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: context.colors.textMuted),
        ),
      ],
    );
  }
}
