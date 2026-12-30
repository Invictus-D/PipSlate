import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/glass_pill_button.dart';
import '../../core/widgets/labeled_field.dart';
import '../psychology/domain/psychology_models.dart';
import '../trades/domain/trade_models.dart';
import 'application/calendar_controller.dart';
import 'domain/calendar_models.dart';

/// Phase 4 Weekly Review Journal screen:
/// - Auto-summary stats (P&L, Win Rate, Top Setup, Worst Symbol, Best/Worst Day)
/// - Carry-forward checklist pulled from the previous week's action items
/// - Weekly reflection prompts and next-week focus items
class WeeklyReviewScreen extends ConsumerStatefulWidget {
  const WeeklyReviewScreen({required this.weekStartKey, super.key});

  final String weekStartKey;

  @override
  ConsumerState<WeeklyReviewScreen> createState() => _WeeklyReviewScreenState();
}

class _WeeklyReviewScreenState extends ConsumerState<WeeklyReviewScreen> {
  final _uuid = const Uuid();
  late final TextEditingController _wentWellCtrl;
  late final TextEditingController _mistakesCtrl;
  late final TextEditingController _lessonsCtrl;
  late final TextEditingController _nextFocusCtrl;

  String? _marketCondition;
  String? _mood;
  double _disciplineScore = 80;
  final Set<int> _checkedCarryForward = {};
  bool _hydrated = false;
  bool _saving = false;
  String? _existingId;
  DateTime? _existingCreatedAt;

  @override
  void initState() {
    super.initState();
    _wentWellCtrl = TextEditingController();
    _mistakesCtrl = TextEditingController();
    _lessonsCtrl = TextEditingController();
    _nextFocusCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _wentWellCtrl.dispose();
    _mistakesCtrl.dispose();
    _lessonsCtrl.dispose();
    _nextFocusCtrl.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant WeeklyReviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weekStartKey != widget.weekStartKey) {
      _hydrated = false;
      _existingId = null;
      _existingCreatedAt = null;
      _marketCondition = null;
      _mood = null;
      _disciplineScore = 80;
      _wentWellCtrl.clear();
      _mistakesCtrl.clear();
      _lessonsCtrl.clear();
      _nextFocusCtrl.clear();
      _checkedCarryForward.clear();
    }
  }

  void _hydrateOnce(List<DailyReviewModel> reviews) {
    if (_hydrated) return;
    final found = findReviewByKey(
      reviews,
      ReviewType.weekly,
      widget.weekStartKey,
    );
    if (found != null) {
      _existingId = found.id;
      _existingCreatedAt = found.createdAt;
      _marketCondition = found.marketCondition;
      _mood = found.mood;
      _disciplineScore = (found.disciplineScore ?? 80).toDouble();
      _wentWellCtrl.text = found.wentWell ?? '';
      _mistakesCtrl.text = found.mistakesSummary ?? '';
      _lessonsCtrl.text = found.lessons ?? '';
      _nextFocusCtrl.text = found.nextFocus ?? '';
    }
    _hydrated = true;
  }

  Future<void> _save() async {
    if (!_hydrated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Still loading review, please wait...')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final model = DailyReviewModel(
        id: _existingId ?? _uuid.v4(),
        reviewType: ReviewType.weekly,
        reviewDate: widget.weekStartKey,
        marketCondition: _marketCondition,
        mood: _mood,
        disciplineScore: _disciplineScore.round(),
        wentWell: _nullIfEmpty(_wentWellCtrl.text),
        mistakesSummary: _nullIfEmpty(_mistakesCtrl.text),
        lessons: _nullIfEmpty(_lessonsCtrl.text),
        nextFocus: _nullIfEmpty(_nextFocusCtrl.text),
        createdAt: _existingCreatedAt ?? now,
        updatedAt: now,
      );
      await ref.read(reviewActionsProvider).save(model);
      _existingId = model.id;
      _existingCreatedAt = model.createdAt;
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Weekly review saved')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save review: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _nullIfEmpty(String s) => s.trim().isEmpty ? null : s.trim();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final wkStart = CalendarEngine.parseDateKey(widget.weekStartKey);
    final summary = CalendarEngine.buildWeeklySummary(
      weekStartDate: wkStart,
      trades: ref.watch(calendarScopedTradesProvider),
    );
    final reviewsAsync = ref.watch(reviewsStreamProvider);
    final reviews = reviewsAsync.value ?? const [];
    if (reviewsAsync.hasValue && !_hydrated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_hydrated) {
          setState(() => _hydrateOnce(reviews));
        }
      });
    }

    final prevWeekKey = CalendarEngine.dateKey(
      DateTime(
        summary.weekStart.year,
        summary.weekStart.month,
        summary.weekStart.day - 7,
      ),
    );
    final prevReview = findReviewByKey(reviews, ReviewType.weekly, prevWeekKey);
    final carryForwardItems =
        prevReview?.focusChecklistItems ?? const <String>[];

    final today = DateUtils.dateOnly(DateTime.now());
    final isFutureWeek = DateUtils.dateOnly(summary.weekStart).isAfter(today);
    final scoreColor = _disciplineScore >= 70
        ? c.profit
        : _disciplineScore >= 45
        ? c.warning
        : c.loss;

    return Scaffold(
      extendBody: true,
      appBar: AppBar(title: const Text('Weekly Review')),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              c.background.withValues(alpha: 0),
              c.background,
              c.background,
            ],
            stops: const [0.0, 0.34, 1.0],
          ),
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 18, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: GlassPillButton(
              height: 50,
              isLoading: _saving,
              label: _saving ? 'Saving...' : 'Save Weekly Review',
              onPressed: _saving ? null : _save,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        children: [
          // Weekly Auto-Summary Stats Card.
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${AppFormatters.shortDate(summary.weekStart)} – ${AppFormatters.shortDate(summary.weekEnd)}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: c.textMuted,
                        ),
                      ),
                    ),
                    if (isFutureWeek) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c.accentSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Upcoming',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: c.accent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  AppFormatters.amount(summary.netPnl, showSign: true),
                  style: tabularStyle(
                    TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: c.pnlColor(summary.netPnl),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${summary.tradeCount} trades  •  Win ${AppFormatters.pct(summary.winRatePct, decimals: 0)} (${summary.winCount}W/${summary.lossCount}L)  •  ${summary.activeDays} active days',
                  style: tabularStyle(
                    TextStyle(fontSize: 12, color: c.textMuted),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryMini(
                        label: 'Top Setup',
                        value: summary.topSetup ?? '—',
                        sub: summary.topSetup == null
                            ? ''
                            : AppFormatters.amount(
                                summary.topSetupPnl,
                                showSign: true,
                              ),
                        subColor: c.pnlColor(summary.topSetupPnl),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryMini(
                        label: 'Costliest Symbol',
                        value: summary.worstSymbol ?? '—',
                        sub: summary.worstSymbol == null
                            ? ''
                            : AppFormatters.amount(
                                summary.worstSymbolPnl,
                                showSign: true,
                              ),
                        subColor: c.pnlColor(summary.worstSymbolPnl),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryMini(
                        label: 'Best Day',
                        value: AppFormatters.amount(
                          summary.bestDayPnl,
                          showSign: true,
                        ),
                        valueColor: c.pnlColor(summary.bestDayPnl),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryMini(
                        label: 'Worst Day',
                        value: AppFormatters.amount(
                          summary.worstDayPnl,
                          showSign: true,
                        ),
                        valueColor: c.pnlColor(summary.worstDayPnl),
                      ),
                    ),
                  ],
                ),
                Builder(
                  builder: (_) {
                    final uniqueTrades = <String, TradeRecord>{
                      for (final t in summary.trades) t.id: t,
                    }.values.toList();
                    final mistakeRows = PsychologyEngine.analyzeMistakeCosts(
                      uniqueTrades,
                    );
                    if (mistakeRows.isEmpty) return const SizedBox.shrink();
                    final top = mistakeRows.first;
                    final costText = top.totalCost <= 0
                        ? AppFormatters.amount(0)
                        : '-${AppFormatters.amount(top.totalCost)}';
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: _SummaryMini(
                        label: 'Costliest Mistake',
                        value: '${top.name} (${top.tradeCount})',
                        sub: costText,
                        subColor: top.totalCost > 0 ? c.loss : c.textMuted,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Carry-forward checklist from last week's action items.
          if (carryForwardItems.isNotEmpty) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Carry-Forward Focus (from Last Week)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < carryForwardItems.length; i++)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      value: _checkedCarryForward.contains(i),
                      title: Text(
                        carryForwardItems[i],
                        style: TextStyle(
                          decoration: _checkedCarryForward.contains(i)
                              ? TextDecoration.lineThrough
                              : null,
                          color: _checkedCarryForward.contains(i)
                              ? c.textMuted
                              : c.textPrimary,
                        ),
                      ),
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            _checkedCarryForward.add(i);
                          } else {
                            _checkedCarryForward.remove(i);
                          }
                        });
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Weekly reflection form.
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly Reflection',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  'Overall market condition',
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: ReviewOptions.marketConditions.map((cond) {
                    return ChoiceChip(
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      label: Text(cond),
                      selected: _marketCondition == cond,
                      onSelected: (_) => setState(
                        () => _marketCondition = _marketCondition == cond
                            ? null
                            : cond,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Weekly discipline score',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_disciplineScore.round()} / 100',
                      style: tabularStyle(
                        TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: scoreColor,
                        ),
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: scoreColor,
                    thumbColor: scoreColor,
                    overlayColor: scoreColor.withValues(alpha: 0.16),
                  ),
                  child: Slider(
                    value: _disciplineScore,
                    min: 0,
                    max: 100,
                    divisions: 20,
                    onChanged: (v) => setState(() => _disciplineScore = v),
                  ),
                ),
                const SizedBox(height: 8),
                LabeledField(
                  label: 'Key wins & strengths this week',
                  child: TextField(
                    controller: _wentWellCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Best setups, execution wins…',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Recurring mistakes / leaks',
                  child: TextField(
                    controller: _mistakesCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Patterns that hurt performance…',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Main takeaways',
                  child: TextField(
                    controller: _lessonsCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Core lessons to carry forward…',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Next week action items (one per line)',
                  child: TextField(
                    controller: _nextFocusCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: '- Cut losers faster\n- Only take A+ ORB setups',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMini extends StatelessWidget {
  const _SummaryMini({
    required this.label,
    required this.value,
    this.sub = '',
    this.valueColor,
    this.subColor,
  });

  final String label;
  final String value;
  final String sub;
  final Color? valueColor;
  final Color? subColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: c.textMuted)),
          const SizedBox(height: 2),
          Text(
            value,
            style: tabularStyle(
              TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: valueColor ?? c.textPrimary,
              ),
            ),
            overflow: TextOverflow.ellipsis,
          ),
          if (sub.isNotEmpty)
            Text(
              sub,
              style: tabularStyle(
                TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: subColor ?? c.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
