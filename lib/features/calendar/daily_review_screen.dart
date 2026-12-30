import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/trade_math.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/glass_pill_button.dart';
import '../../core/widgets/labeled_field.dart';
import '../trades/domain/trade_models.dart';
import 'application/calendar_controller.dart';
import 'domain/calendar_models.dart';

/// Phase 4 Daily Review Journal screen showing day stats, linked trades,
/// structured reflection prompts, market condition, mood, and discipline score.
class DailyReviewScreen extends ConsumerStatefulWidget {
  const DailyReviewScreen({required this.dateKey, super.key});

  final String dateKey;

  @override
  ConsumerState<DailyReviewScreen> createState() => _DailyReviewScreenState();
}

class _DailyReviewScreenState extends ConsumerState<DailyReviewScreen> {
  final _uuid = const Uuid();
  late final TextEditingController _wentWellCtrl;
  late final TextEditingController _mistakesCtrl;
  late final TextEditingController _lessonsCtrl;
  late final TextEditingController _nextFocusCtrl;

  String? _marketCondition;
  String? _mood;
  double _disciplineScore = 80;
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
  void didUpdateWidget(covariant DailyReviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dateKey != widget.dateKey) {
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
    }
  }

  void _hydrateOnce(List<DailyReviewModel> reviews) {
    if (_hydrated) return;
    final found = findReviewByKey(reviews, ReviewType.daily, widget.dateKey);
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
        reviewType: ReviewType.daily,
        reviewDate: widget.dateKey,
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
      ).showSnackBar(const SnackBar(content: Text('Daily review saved')));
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
    final date = CalendarEngine.parseDateKey(widget.dateKey);
    final trades = CalendarEngine.tradesOnDate(
      ref.watch(calendarDayTradesProvider(widget.dateKey)),
      date,
    );
    final reviewsAsync = ref.watch(reviewsStreamProvider);
    if (reviewsAsync.hasValue && !_hydrated) {
      final list = reviewsAsync.value!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_hydrated) {
          setState(() => _hydrateOnce(list));
        }
      });
    }

    final realized = trades
        .where((t) => t.status == TradeStatus.closed || t.totalExitQty > 0)
        .toList();
    final netPnl = realized.fold<double>(0, (sum, t) => sum + t.netPnl);
    final charges = realized.fold<double>(0, (sum, t) => sum + t.totalCharges);
    final wins = realized.where((t) => t.netPnl > 0).length;
    final winRate = realized.isEmpty ? 0.0 : (wins / realized.length) * 100;
    final openCount = trades.length - realized.length;

    final today = DateUtils.dateOnly(DateTime.now());
    final isFutureDate = DateUtils.dateOnly(date).isAfter(today);
    final scoreColor = _disciplineScore >= 70
        ? c.profit
        : _disciplineScore >= 45
        ? c.warning
        : c.loss;

    return Scaffold(
      extendBody: true,
      appBar: AppBar(title: const Text('Daily Review')),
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
              label: _saving ? 'Saving...' : 'Save Daily Review',
              onPressed: _saving ? null : _save,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        children: [
          // Day auto-summary card.
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${AppFormatters.shortDate(date)} · Net P&L',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                          if (isFutureDate) ...[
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
                      const SizedBox(height: 2),
                      Text(
                        AppFormatters.amount(netPnl, showSign: true),
                        style: tabularStyle(
                          TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: c.pnlColor(netPnl),
                          ),
                        ),
                      ),
                      Text(
                        '${realized.length} closed${openCount > 0 ? ' (+$openCount open)' : ''}  •  Win ${AppFormatters.pct(winRate, decimals: 0)}  •  Fees ${AppFormatters.amount(charges)}',
                        style: tabularStyle(
                          TextStyle(fontSize: 11.5, color: c.textMuted),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => context.push('/trades/new'),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Log'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Quick-linked trades taken on this day.
          if (trades.isNotEmpty) ...[
            Text(
              'Trades on ${AppFormatters.shortDate(date)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final t in trades) ...[
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                onTap: () => context.push('/trades/${t.id}'),
                child: Row(
                  children: [
                    Text(
                      t.direction == TradeDirection.long ? 'L' : 'S',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: t.direction == TradeDirection.long
                            ? c.profit
                            : c.loss,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t.symbol,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      AppFormatters.amount(t.netPnl, showSign: true),
                      style: tabularStyle(
                        TextStyle(
                          fontWeight: FontWeight.w700,
                          color: c.pnlColor(t.netPnl),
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
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 6),
          ],

          // Daily Review Journal Form.
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reflection',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 14),
                Text(
                  'Market condition',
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
                const SizedBox(height: 14),
                Text(
                  'Daily mood',
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: ReviewOptions.moods.map((mood) {
                    return ChoiceChip(
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      label: Text(mood),
                      selected: _mood == mood,
                      onSelected: (_) =>
                          setState(() => _mood = _mood == mood ? null : mood),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Discipline score',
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
                  label: 'What went well today?',
                  child: TextField(
                    controller: _wentWellCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Good setups, patience, rule adherence…',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Mistakes made',
                  child: TextField(
                    controller: _mistakesCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Early exit, FOMO, oversized…',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Lessons learned',
                  child: TextField(
                    controller: _lessonsCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Key takeaway from today…',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: "Tomorrow's focus (one per line)",
                  child: TextField(
                    controller: _nextFocusCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText:
                          '- Wait for candle close\n- Stick to max 2 trades',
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
