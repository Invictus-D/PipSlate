import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/color_utils.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/blur_pill.dart';
import '../../core/widgets/compact_capsule_switcher.dart';
import '../../core/widgets/glass_pill_button.dart';
import '../../core/widgets/labeled_field.dart';
import '../analytics/application/analytics_controller.dart';
import '../analytics/widgets/dashboard_filter_bar.dart';
import '../settings/theme_controller.dart';
import 'application/psychology_controller.dart';
import 'domain/psychology_models.dart';

/// Phase 5 Psychology & Discipline screen:
/// - Discipline Score trend vs Net P&L chart with Pearson correlation pill
/// - Cost of Mistakes report + Manage Mistakes CRUD sheet
/// - Pre-Trade / Post-Trade Mood performance analytics
/// - Pre-Trade Rule Checklist Templates CRUD manager
class PsychologyScreen extends ConsumerStatefulWidget {
  const PsychologyScreen({super.key});

  @override
  ConsumerState<PsychologyScreen> createState() => _PsychologyScreenState();
}

class _PsychologyScreenState extends ConsumerState<PsychologyScreen> {
  static const _palette = <String>[
    '#EF4444',
    '#F59E0B',
    '#3B82F6',
    '#8B5CF6',
    '#EC4899',
    '#10B981',
    '#06B6D4',
    '#F97316',
  ];

  bool _showPreMood = true;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final trend = ref.watch(disciplineTrendProvider);
    final correlation = ref.watch(disciplineCorrelationProvider);
    final mistakeCosts = ref.watch(mistakeCostReportProvider);
    final mistakes =
        ref.watch(mistakesStreamProvider).value ?? const <MistakeModel>[];
    final templates =
        ref.watch(checklistTemplatesStreamProvider).value ??
        const <ChecklistTemplateModel>[];
    final moodRows = ref.watch(
      _showPreMood ? preMoodAnalyticsProvider : postMoodAnalyticsProvider,
    );

    final totalMistakeCost = mistakeCosts.fold<double>(
      0,
      (sum, row) => sum + row.totalCost,
    );
    final avgDiscipline = trend.isEmpty
        ? null
        : trend.fold<double>(0, (sum, p) => sum + p.avgScore) / trend.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Psychology'),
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
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          const GlobalAnalyticsFilterBar(),
          const SizedBox(height: 16),

          // Summary Row.
          Row(
            children: [
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AVG DISCIPLINE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: c.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        avgDiscipline == null
                            ? '—'
                            : '${avgDiscipline.round()}/100',
                        style: tabularStyle(
                          TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: avgDiscipline == null
                                ? c.textPrimary
                                : avgDiscipline >= 80
                                ? c.profit
                                : avgDiscipline >= 60
                                ? c.warning
                                : c.loss,
                          ),
                        ),
                      ),
                      Text(
                        '${trend.length} tracked day${trend.length == 1 ? '' : 's'}',
                        style: TextStyle(fontSize: 11, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'COST OF MISTAKES',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: c.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppFormatters.money(
                          totalMistakeCost,
                          currency: ref.watch(activeCurrencyProvider),
                        ),
                        style: tabularStyle(
                          TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: totalMistakeCost > 0
                                ? c.loss
                                : c.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${mistakeCosts.fold<int>(0, (s, r) => s + r.tradeCount)} flagged trade(s)',
                        style: TextStyle(fontSize: 11, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Discipline Score vs P&L Trend.
          _DisciplineTrendCard(trend: trend, correlation: correlation),
          const SizedBox(height: 16),

          // Cost of Mistakes Report.
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Cost of Mistakes',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          _openManageMistakesSheet(context, mistakes),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Manage'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (mistakeCosts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No mistakes flagged in this filter range. Nice discipline!',
                      style: TextStyle(fontSize: 13, color: c.textMuted),
                    ),
                  )
                else ...[
                  for (final row in mistakeCosts) ...[
                    _MistakeCostBar(
                      row: row,
                      maxCost: mistakeCosts.first.totalCost <= 0
                          ? 1
                          : mistakeCosts.first.totalCost,
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Emotion / Mood Performance Analytics.
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Mood Performance',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                CompactCapsuleSwitcher<bool>(
                  height: 38,
                  useBlur: ref.watch(dockBlurProvider),
                  segments: const [
                    CapsuleSegment(value: true, label: 'Pre-Trade'),
                    CapsuleSegment(value: false, label: 'Post-Trade'),
                  ],
                  selected: _showPreMood,
                  onChanged: (v) => setState(() => _showPreMood = v),
                ),
                const SizedBox(height: 14),
                if (moodRows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No ${_showPreMood ? 'pre-trade' : 'post-trade'} moods logged yet.',
                      style: TextStyle(fontSize: 13, color: c.textMuted),
                    ),
                  )
                else
                  for (var i = 0; i < moodRows.length; i++) ...[
                    _MoodRowTile(row: moodRows[i]),
                    if (i < moodRows.length - 1) const Divider(height: 16),
                  ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Pre-Trade Rule Checklist Templates.
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Checklist Templates',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _openTemplateEditorDialog(context, null),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (templates.isEmpty)
                  Text(
                    'Create a pre-trade rule checklist template to auto-load inside new trades.',
                    style: TextStyle(fontSize: 13, color: c.textMuted),
                  )
                else
                  for (var i = 0; i < templates.length; i++) ...[
                    _TemplateTile(
                      template: templates[i],
                      onEdit: () =>
                          _openTemplateEditorDialog(context, templates[i]),
                      onDelete: () =>
                          _confirmDeleteTemplate(context, templates[i]),
                    ),
                    if (i < templates.length - 1) const Divider(height: 16),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openManageMistakesSheet(
    BuildContext context,
    List<MistakeModel> initialMistakes,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (ctx, scrollCtrl) {
          return Consumer(
            builder: (consumerCtx, sheetRef, _) {
              final c = consumerCtx.colors;
              final list =
                  sheetRef.watch(mistakesStreamProvider).value ??
                  initialMistakes;
              return SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Manage Mistake Tags',
                              style: Theme.of(
                                consumerCtx,
                              ).textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.icon(
                            onPressed: () =>
                                _openMistakeDialog(consumerCtx, null),
                            icon: const Icon(Icons.add_rounded, size: 16),
                            label: const Text('Add'),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: list.isEmpty
                          ? Center(
                              child: Text(
                                'No mistake categories defined.',
                                style: TextStyle(color: c.textMuted),
                              ),
                            )
                          : ListView.separated(
                              controller: scrollCtrl,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              itemCount: list.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 6),
                              itemBuilder: (itemCtx, idx) {
                                final m = list[idx];
                                final color = parseHexColor(m.colorHex);
                                return AppCard(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              m.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            if (m.description != null &&
                                                m.description!.isNotEmpty)
                                              Text(
                                                m.description!,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: c.textMuted,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            _openMistakeDialog(consumerCtx, m),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () => _confirmDeleteMistake(
                                          consumerCtx,
                                          m,
                                        ),
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 18,
                                          color: c.loss,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openMistakeDialog(
    BuildContext context,
    MistakeModel? existing,
  ) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    var selectedHex = existing?.colorHex ?? _palette.first;
    String? inlineError;
    final existingNames =
        (ref.read(mistakesStreamProvider).value ?? const <MistakeModel>[])
            .where((m) => m.id != existing?.id)
            .map((m) => m.name.trim().toLowerCase())
            .toSet();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Text(existing == null ? 'New Mistake Tag' : 'Edit Mistake'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabeledField(
                    label: 'Name',
                    child: TextField(
                      controller: nameCtrl,
                      onChanged: (_) {
                        if (inlineError != null) {
                          setDialogState(() => inlineError = null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'e.g. Chasing Entry, Early Exit',
                        errorText: inlineError,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: 'Description (optional)',
                    child: TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Short reminder of this mistake…',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Color', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _palette.map((hex) {
                      final color = parseHexColor(hex);
                      final isSelected =
                          hex.toUpperCase() == selectedHex.toUpperCase();
                      return InkWell(
                        onTap: () => setDialogState(() => selectedHex = hex),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(
                                    color: ctx.colors.textPrimary,
                                    width: 2.5,
                                  )
                                : null,
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(false),
                child: const Text('Cancel'),
              ),
              GlassPillButton(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                label: existing == null ? 'Create' : 'Save',
                onPressed: () {
                  final candidate = nameCtrl.text.trim();
                  if (candidate.isEmpty) {
                    setDialogState(() => inlineError = 'Enter a mistake name');
                    return;
                  }
                  if (existingNames.contains(candidate.toLowerCase())) {
                    setDialogState(
                      () => inlineError = 'A mistake with this name exists',
                    );
                    return;
                  }
                  Navigator.of(dialogCtx).pop(true);
                },
              ),
            ],
          );
        },
      ),
    );

    final name = nameCtrl.text.trim();
    final desc = descCtrl.text.trim();
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      nameCtrl.dispose();
      descCtrl.dispose();
    });

    if (confirmed != true || name.isEmpty || !mounted) return;
    final messenger = ScaffoldMessenger.of(this.context);
    try {
      await ref
          .read(psychologyActionsProvider)
          .saveMistake(
            MistakeModel(
              id: existing?.id ?? const Uuid().v4(),
              name: name,
              colorHex: selectedHex,
              isDefault: existing?.isDefault ?? false,
              description: desc.isEmpty ? null : desc,
            ),
          );
    } on StateError catch (err) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(err.message)));
      }
    }
  }

  Future<void> _confirmDeleteMistake(
    BuildContext context,
    MistakeModel mistake,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Mistake Tag?'),
        content: Text('Remove "${mistake.name}" from your mistake categories?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.loss,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await ref.read(psychologyActionsProvider).deleteMistake(mistake.id);
  }

  Future<void> _openTemplateEditorDialog(
    BuildContext context,
    ChecklistTemplateModel? existing,
  ) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final itemsCtrl = TextEditingController(
      text: existing == null
          ? ''
          : existing.items.map((item) => item.label).join('\n'),
    );
    var isDefault = existing?.isDefault ?? false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? 'New Checklist Template'
                : 'Edit Checklist Template',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabeledField(
                  label: 'Template Name',
                  child: TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      hintText: 'e.g. London session rules',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Checklist Items (one per line)',
                  child: TextField(
                    controller: itemsCtrl,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      hintText:
                          'Trend aligned on 15m?\nRisk <= 1%?\nNot revenge trading?',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Default for new trades',
                    style: TextStyle(fontSize: 13),
                  ),
                  value: isDefault,
                  onChanged: (v) => setDialogState(() => isDefault = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Cancel'),
            ),
            GlassPillButton(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              label: existing == null ? 'Create' : 'Save',
              onPressed: () => Navigator.of(dialogCtx).pop(true),
            ),
          ],
        ),
      ),
    );

    final name = nameCtrl.text.trim();
    final rawLines = itemsCtrl.text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      nameCtrl.dispose();
      itemsCtrl.dispose();
    });

    if (confirmed != true || name.isEmpty || !context.mounted) return;
    const uuid = Uuid();
    final templateId = existing?.id ?? uuid.v4();
    await ref
        .read(psychologyActionsProvider)
        .saveChecklistTemplate(
          ChecklistTemplateModel(
            id: templateId,
            name: name,
            playbookId: existing?.playbookId,
            isDefault: isDefault,
            items: [
              for (var i = 0; i < rawLines.length; i++)
                ChecklistTemplateItemModel(
                  id: uuid.v4(),
                  templateId: templateId,
                  label: rawLines[i],
                  sortOrder: i,
                ),
            ],
          ),
        );
  }

  Future<void> _confirmDeleteTemplate(
    BuildContext context,
    ChecklistTemplateModel template,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Template?'),
        content: Text('Delete checklist template "${template.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.loss,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await ref
        .read(psychologyActionsProvider)
        .deleteChecklistTemplate(template.id);
  }
}

class _DisciplineTrendChart extends StatelessWidget {
  const _DisciplineTrendChart({required this.points});

  final List<DisciplinePoint> points;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final spots = [
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].avgScore),
    ];

    return SizedBox(
      height: 190,
      child: RepaintBoundary(
        child: LineChart(
          duration: Duration.zero,
          LineChartData(
          minY: 0,
          maxY: 100,
          gridData: FlGridData(
            show: true,
            horizontalInterval: 25,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: c.border, strokeWidth: 0.8),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: 25,
                getTitlesWidget: (val, _) => Text(
                  val.toInt().toString(),
                  style: tabularStyle(
                    TextStyle(fontSize: 10, color: c.textMuted),
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: points.length <= 6
                    ? 1
                    : (points.length / 5).ceilToDouble(),
                getTitlesWidget: (val, _) {
                  final idx = val.toInt();
                  if (idx < 0 || idx >= points.length) {
                    return const SizedBox.shrink();
                  }
                  final step = points.length <= 6
                      ? 1
                      : (points.length / 5).ceil();
                  if (idx != points.length - 1 &&
                      points.length - 1 - idx < step * 0.65) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      points[idx].label,
                      style: tabularStyle(
                        TextStyle(fontSize: 10, color: c.textMuted),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => c.surfaceElevated,
              tooltipBorderRadius: BorderRadius.circular(10),
              getTooltipItems: (touchedSpots) => touchedSpots.map((spot) {
                final idx = spot.x.round().clamp(0, points.length - 1);
                final pt = points[idx];
                return LineTooltipItem(
                  '${pt.label}\nScore: ${pt.avgScore.round()}/100\n'
                  '${AppFormatters.amount(pt.netPnl, showSign: true)}',
                  tabularStyle(
                    TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: c.pnlColor(pt.netPnl),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              preventCurveOverShooting: true,
              color: c.accent,
              barWidth: 2.5,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, _, _, idx) {
                  final pt = points[idx.clamp(0, points.length - 1)];
                  return FlDotCirclePainter(
                    radius: 4,
                    color: c.pnlColor(pt.netPnl),
                    strokeWidth: 1.5,
                    strokeColor: c.surface,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: c.accent.withValues(alpha: 0.12),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

class _DisciplineTrendCard extends StatefulWidget {
  const _DisciplineTrendCard({required this.trend, required this.correlation});

  final List<DisciplinePoint> trend;
  final double? correlation;

  @override
  State<_DisciplineTrendCard> createState() => _DisciplineTrendCardState();
}

class _DisciplineTrendCardState extends State<_DisciplineTrendCard> {
  bool _smoothed = false;

  List<DisciplinePoint> _displayPoints() {
    final raw = widget.trend;
    if (!_smoothed || raw.length < 3) return raw;
    final out = <DisciplinePoint>[];
    for (var i = 0; i < raw.length; i++) {
      final start = (i - 6).clamp(0, i);
      final window = raw.sublist(start, i + 1);
      final avgScore =
          window.fold<double>(0, (s, p) => s + p.avgScore) / window.length;
      final sumPnl = window.fold<double>(0, (s, p) => s + p.netPnl);
      out.add(
        DisciplinePoint(
          dateKey: raw[i].dateKey,
          label: raw[i].label,
          avgScore: avgScore,
          netPnl: sumPnl,
          tradeCount: window.fold<int>(0, (s, p) => s + p.tradeCount),
        ),
      );
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final correlation = widget.correlation;
    final points = _displayPoints();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Discipline Trend vs P&L',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              BlurPill(
                sigma: 0,
                showBorder: false,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  correlation == null
                      ? 'r = —'
                      : 'r = ${correlation >= 0 ? '+' : ''}${correlation.toStringAsFixed(2)}',
                  style: tabularStyle(
                    TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: correlation == null
                          ? c.textMuted
                          : correlation >= 0
                          ? c.profit
                          : c.loss,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            correlation == null
                ? 'Log at least 2 days with discipline scores to compute correlation.'
                : correlation >= 0.4
                ? 'Higher discipline strongly aligns with better P&L.'
                : correlation <= -0.4
                ? 'Review sizing/rules — negative score-to-P&L correlation.'
                : 'Moderate or neutral correlation across tracked days.',
            style: TextStyle(fontSize: 12, color: c.textMuted),
          ),
          if (widget.trend.length >= 4) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Daily'),
                  selected: !_smoothed,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _smoothed = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('7d Avg'),
                  selected: _smoothed,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _smoothed = true),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          if (points.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No discipline scores in the selected range.',
                  style: TextStyle(fontSize: 13, color: c.textMuted),
                ),
              ),
            )
          else
            _DisciplineTrendChart(points: points),
        ],
      ),
    );
  }
}

class _MistakeCostBar extends StatelessWidget {
  const _MistakeCostBar({required this.row, required this.maxCost});

  final MistakeCostRow row;
  final double maxCost;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = parseHexColor(row.colorHex);
    final fraction = (row.totalCost / maxCost).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${row.name} (${row.tradeCount})',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              AppFormatters.amount(row.totalCost),
              style: tabularStyle(
                TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: row.totalCost > 0 ? c.loss : c.textMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 7,
            backgroundColor: c.surfaceElevated,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _MoodRowTile extends StatelessWidget {
  const _MoodRowTile({required this.row});

  final MoodPerformanceRow row;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                row.mood,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${row.tradeCount} trade${row.tradeCount == 1 ? '' : 's'}  •  '
                'Win ${AppFormatters.pct(row.winRatePct, decimals: 0)}  •  '
                '${row.avgR == null ? '—' : AppFormatters.rMultiple(row.avgR!)}',
                style: tabularStyle(
                  TextStyle(fontSize: 11, color: c.textMuted),
                ),
              ),
            ],
          ),
        ),
        Text(
          AppFormatters.amount(row.netPnl, showSign: true),
          style: tabularStyle(
            TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.pnlColor(row.netPnl),
            ),
          ),
        ),
      ],
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    required this.template,
    required this.onEdit,
    required this.onDelete,
  });

  final ChecklistTemplateModel template;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      template.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (template.isDefault) ...[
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
                        'DEFAULT',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: c.accent,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '${template.items.length} rule item${template.items.length == 1 ? '' : 's'}',
                style: TextStyle(fontSize: 12, color: c.textMuted),
              ),
            ],
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined, size: 18),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: onDelete,
          icon: Icon(Icons.delete_outline_rounded, size: 18, color: c.loss),
        ),
      ],
    );
  }
}
