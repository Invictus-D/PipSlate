import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/color_utils.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/trade_math.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/compact_capsule_switcher.dart';
import '../../core/widgets/glass_pill_button.dart';
import '../../core/widgets/labeled_field.dart';
import '../analytics/application/analytics_controller.dart';
import '../analytics/widgets/dashboard_filter_bar.dart';
import '../trades/application/trades_controller.dart';
import '../trades/domain/trade_models.dart';
import 'application/psychology_controller.dart';
import 'domain/psychology_models.dart';

/// Phase 5 Playbooks & Strategy Comparison screen:
/// - Tab 1: Playbooks CRUD (rules, ideal market conditions, example charts)
/// - Tab 2: Side-by-side Strategy Comparison (P&L, Win%, PF, Expectancy, Avg R, Max DD)
class PlaybooksScreen extends ConsumerWidget {
  const PlaybooksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Playbooks'),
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
          bottom: const CapsuleTabBar(
            tabs: ['Playbooks', 'Comparison'],
            maxWidth: 260,
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openPlaybookEditor(context, ref, null),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New Playbook'),
        ),
        body: const TabBarView(
          children: [_PlaybooksListTab(), _StrategyComparisonTab()],
        ),
      ),
    );
  }

  static Future<void> _openPlaybookEditor(
    BuildContext context,
    WidgetRef ref,
    PlaybookModel? existing,
  ) async {
    const palette = <String>[
      '#10B981',
      '#3B82F6',
      '#8B5CF6',
      '#F59E0B',
      '#EF4444',
      '#06B6D4',
      '#EC4899',
      '#F97316',
    ];
    const uuid = Uuid();
    final playbookId = existing?.id ?? uuid.v4();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final entryCtrl = TextEditingController(text: existing?.entryRules ?? '');
    final exitCtrl = TextEditingController(text: existing?.exitRules ?? '');
    final condCtrl = TextEditingController(
      text: existing?.idealConditions ?? '',
    );
    var colorHex = existing?.colorHex ?? palette.first;
    final examples = [
      ...(existing?.examples ?? const <PlaybookExampleModel>[]),
    ];
    final addedPaths = <String>[];
    final removedPaths = <String>[];
    String? nameError;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final c = ctx.colors;
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder: (_, scrollCtrl) => SafeArea(
              top: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            existing == null ? 'New Playbook' : 'Edit Playbook',
                            style: Theme.of(ctx).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GlassPillButton.secondary(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          label: 'Cancel',
                          onPressed: () => Navigator.of(sheetCtx).pop(false),
                        ),
                        const SizedBox(width: 8),
                        GlassPillButton(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          label: 'Save',
                          onPressed: () {
                            if (nameCtrl.text.trim().isEmpty) {
                              setSheetState(
                                () => nameError = 'Enter a playbook name',
                              );
                              return;
                            }
                            Navigator.of(sheetCtx).pop(true);
                          },
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView(
                      controller: scrollCtrl,
                      padding: EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        16 + MediaQuery.viewInsetsOf(ctx).bottom,
                      ),
                        children: [
                          LabeledField(
                            label: 'Playbook Name',
                            child: TextField(
                              controller: nameCtrl,
                              onChanged: (_) {
                                if (nameError != null) {
                                  setSheetState(() => nameError = null);
                                }
                              },
                              decoration: InputDecoration(
                                hintText: 'e.g. ORB Breakout, VWAP Pullback',
                                errorText: nameError,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Accent Color',
                            style: TextStyle(fontSize: 12, color: c.textMuted),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: palette.map((hex) {
                              final color = parseHexColor(hex);
                              final selected =
                                  hex.toUpperCase() == colorHex.toUpperCase();
                              return InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () =>
                                    setSheetState(() => colorHex = hex),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: selected
                                        ? Border.all(
                                            color: c.textPrimary,
                                            width: 2.5,
                                          )
                                        : null,
                                  ),
                                  child: selected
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
                          const SizedBox(height: 14),
                          LabeledField(
                            label: 'Overview / Edge',
                            child: TextField(
                              controller: descCtrl,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                hintText: 'Describe the setup edge…',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          LabeledField(
                            label: 'Entry Criteria / Rules',
                            child: TextField(
                              controller: entryCtrl,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                hintText:
                                    '• Trigger candle\n• Volume confirmation',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          LabeledField(
                            label: 'Exit & Risk Rules',
                            child: TextField(
                              controller: exitCtrl,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                hintText:
                                    '• Stop loss placement\n• Partial TP plan',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          LabeledField(
                            label: 'Ideal Market Conditions',
                            child: TextField(
                              controller: condCtrl,
                              decoration: const InputDecoration(
                                hintText: 'e.g. Trending / High VIX open',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Example Charts (${examples.length})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  try {
                                    final path = await ref
                                        .read(screenshotStorageProvider)
                                        .pickAndSave(source: ImageSource.gallery);
                                    if (path == null || !ctx.mounted) return;
                                    addedPaths.add(path);
                                    setSheetState(() {
                                      examples.add(
                                        PlaybookExampleModel(
                                          id: uuid.v4(),
                                          playbookId: playbookId,
                                          filePath: path,
                                          createdAt: DateTime.now(),
                                        ),
                                      );
                                    });
                                  } catch (e) {
                                    if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Could not add image: $e',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 16,
                                ),
                                label: const Text('Add'),
                              ),
                            ],
                          ),
                          if (examples.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 90,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: examples.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (_, idx) {
                                  final ex = examples[idx];
                                  final file = File(ex.filePath);
                                  return Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          width: 120,
                                          height: 90,
                                          color: c.surfaceElevated,
                                          child: Image.file(
                                            file,
                                            cacheWidth: 480,
                                            errorBuilder: (_, error, _) => error is FileSystemException
                                                ? const Icon(Icons.image_outlined, size: 28)
                                                : const Icon(Icons.broken_image_outlined),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 4,
                                        right: 4,
                                        child: InkWell(
                                          onTap: () => setSheetState(() {
                                            final removed = examples.removeAt(
                                              idx,
                                            );
                                            removedPaths.add(removed.filePath);
                                          }),
                                          child: Container(
                                            padding: const EdgeInsets.all(3),
                                            decoration: const BoxDecoration(
                                              color: Colors.black54,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close_rounded,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
        },
      ),
    );

    final name = nameCtrl.text.trim();
    final desc = descCtrl.text.trim();
    final entry = entryCtrl.text.trim();
    final exit = exitCtrl.text.trim();
    final cond = condCtrl.text.trim();

    Future<void>.delayed(const Duration(milliseconds: 300), () {
      nameCtrl.dispose();
      descCtrl.dispose();
      entryCtrl.dispose();
      exitCtrl.dispose();
      condCtrl.dispose();
    });

    if (saved != true || name.isEmpty || !context.mounted) {
      for (final p in addedPaths) {
        try {
          final f = File(p);
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
      return;
    }
    final now = DateTime.now();
    await ref
        .read(psychologyActionsProvider)
        .savePlaybook(
          PlaybookModel(
            id: playbookId,
            name: name,
            colorHex: colorHex,
            description: desc.isEmpty ? null : desc,
            entryRules: entry.isEmpty ? null : entry,
            exitRules: exit.isEmpty ? null : exit,
            idealConditions: cond.isEmpty ? null : cond,
            examples: examples,
            createdAt: existing?.createdAt ?? now,
            updatedAt: now,
          ),
        );
    final keptPaths = examples.map((e) => e.filePath).toSet();
    for (final p in removedPaths) {
      if (keptPaths.contains(p)) continue;
      try {
        final f = File(p);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }
}

final _playbookLinkedStatsProvider = Provider.autoDispose
    .family<
      ({
        List<TradeRecord> linked,
        int closedCount,
        double netPnl,
        double winRate,
      }),
      String
    >((ref, playbookId) {
      final allTrades =
          ref.watch(allTradesStreamProvider).value ?? const <TradeRecord>[];
      final linked =
          allTrades.where((t) => t.playbookId == playbookId).toList()
            ..sort((a, b) => b.entryAt.compareTo(a.entryAt));
      var closedCount = 0;
      var netPnl = 0.0;
      var wins = 0;
      for (final t in linked) {
        if (t.status == TradeStatus.closed) {
          closedCount++;
          netPnl += t.netPnl;
          if (t.netPnl > 0) wins++;
        }
      }
      final winRate = closedCount == 0 ? 0.0 : (wins / closedCount) * 100.0;
      return (
        linked: linked,
        closedCount: closedCount,
        netPnl: netPnl,
        winRate: winRate,
      );
    });

class _PlaybookLinkedTradesSheet extends ConsumerWidget {
  const _PlaybookLinkedTradesSheet({
    required this.playbookId,
    required this.title,
    required this.accent,
  });

  final String playbookId;
  final String title;
  final Color accent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final stats = ref.watch(_playbookLinkedStatsProvider(playbookId));
    final currency = ref.watch(activeCurrencyProvider);
    final linked = stats.linked;
    final netPnl = stats.netPnl;
    final winRate = stats.winRate;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, scrollCtrl) => SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    AppFormatters.money(
                      netPnl,
                      currency: currency,
                      showSign: true,
                    ),
                    style: tabularStyle(
                      TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: c.pnlColor(netPnl),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  Text(
                    '${linked.length} trade${linked.length == 1 ? '' : 's'}'
                    '  •  ${stats.closedCount} closed'
                    '  •  Win ${AppFormatters.pct(winRate, decimals: 0)}',
                    style: TextStyle(fontSize: 12, color: c.textMuted),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: linked.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No trades linked to this playbook yet.',
                          style: TextStyle(color: c.textMuted),
                        ),
                      ),
                    )
                  : ListView.separated(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.all(16),
                      itemCount: linked.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        final t = linked[i];
                        return AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          onTap: () {
                            final router = GoRouter.of(context);
                            Navigator.of(context).pop();
                            router.push('/trades/${t.id}');
                          },
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.symbol,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${AppFormatters.shortDate(t.entryAt)} • ${t.direction == TradeDirection.long ? 'Long' : 'Short'}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: c.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                t.status == TradeStatus.open &&
                                        t.totalExitQty <= 0
                                    ? 'Open'
                                    : AppFormatters.money(
                                        t.netPnl,
                                        currency: currency,
                                        showSign: true,
                                      ),
                                style: tabularStyle(
                                  TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: t.status == TradeStatus.open &&
                                            t.totalExitQty <= 0
                                        ? c.accent
                                        : c.pnlColor(t.netPnl),
                                  ),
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
      ),
    );
  }
}

class _PlaybooksListTab extends ConsumerWidget {
  const _PlaybooksListTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final playbooks =
        ref.watch(playbooksStreamProvider).value ?? const <PlaybookModel>[];

    if (playbooks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No playbooks yet. Tap "New Playbook" to document your edge & setup rules.',
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textMuted),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      itemCount: playbooks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, idx) {
        final pb = playbooks[idx];
        final accent = parseHexColor(pb.colorHex);
        return AppCard(
          onTap: () => _openLinkedTradesSheet(context, ref, pb),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      pb.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Playbook options',
                    icon: Icon(Icons.more_vert_rounded, color: c.textMuted),
                    onSelected: (action) {
                      if (action == 'edit') {
                        PlaybooksScreen._openPlaybookEditor(context, ref, pb);
                      } else if (action == 'delete') {
                        _confirmDelete(context, ref, pb);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit playbook'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(color: c.loss),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (pb.description != null && pb.description!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  pb.description!,
                  style: TextStyle(fontSize: 13, color: c.textSecondary),
                ),
              ],
              if (pb.idealConditions != null &&
                  pb.idealConditions!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Ideal: ${pb.idealConditions!}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                ),
              ],
              if (pb.entryRules != null && pb.entryRules!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'ENTRY RULES',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: c.textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  pb.entryRules!,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: c.textSecondary,
                  ),
                ),
              ],
              if (pb.exitRules != null && pb.exitRules!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'EXIT RULES',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: c.textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  pb.exitRules!,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: c.textSecondary,
                  ),
                ),
              ],
              if (pb.examples.isNotEmpty) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: pb.examples.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final f = File(pb.examples[i].filePath);
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 104,
                          color: c.surfaceElevated,
                          child: Image.file(
                            f,
                            cacheWidth: 480,
                            errorBuilder: (_, error, _) => error is FileSystemException
                                ? const Icon(Icons.image_outlined, size: 22)
                                : const Icon(Icons.broken_image_outlined),
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static void _openLinkedTradesSheet(
    BuildContext context,
    WidgetRef ref,
    PlaybookModel pb,
  ) {
    _openLinkedTradesSheetById(
      context,
      pb.id,
      pb.name,
      parseHexColor(pb.colorHex),
    );
  }

  static void _openLinkedTradesSheetById(
    BuildContext context,
    String playbookId,
    String title,
    Color accent,
  ) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => _PlaybookLinkedTradesSheet(
        playbookId: playbookId,
        title: title,
        accent: accent,
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    PlaybookModel pb,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Playbook?'),
        content: Text(
          'Delete "${pb.name}"? Linked trades will stay intact and be unlinked.',
        ),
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
    if (confirmed != true || !context.mounted) return;
    final storage = ref.read(screenshotStorageProvider);
    await ref.read(psychologyActionsProvider).deletePlaybook(pb.id);
    for (final ex in pb.examples) {
      await storage.deleteIfExists(ex.filePath);
    }
  }
}

class _StrategyComparisonTab extends ConsumerWidget {
  const _StrategyComparisonTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final rows = ref.watch(playbookComparisonProvider);
    final currency = ref.watch(activeCurrencyProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        const GlobalAnalyticsFilterBar(),
        const SizedBox(height: 16),
        if (rows.isEmpty)
          AppCard(
            child: Text(
              'Add playbooks and link trades to compare strategies side by side.',
              style: TextStyle(fontSize: 13, color: c.textMuted),
            ),
          )
        else
          for (final row in rows) ...[
            _PlaybookCompareCard(row: row, currency: currency),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _PlaybookCompareCard extends StatelessWidget {
  const _PlaybookCompareCard({required this.row, this.currency});

  final PlaybookComparisonRow row;
  final String? currency;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final accent = parseHexColor(row.colorHex);
    final pfText = row.profitFactor.isInfinite
        ? '∞'
        : row.profitFactor.toStringAsFixed(2);

    return AppCard(
      onTap: () => _PlaybooksListTab._openLinkedTradesSheetById(
        context,
        row.playbookId,
        row.name,
        accent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  row.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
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
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: c.pnlColor(row.netPnl),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            '${row.tradeCount} closed trade${row.tradeCount == 1 ? '' : 's'}',
            style: TextStyle(fontSize: 11, color: c.textMuted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MetricCell(
                label: 'Win Rate',
                value: AppFormatters.pct(row.winRatePct, decimals: 1),
              ),
              _MetricCell(label: 'Profit Factor', value: pfText),
              _MetricCell(
                label: 'Expectancy',
                value: AppFormatters.money(
                  row.expectancy,
                  currency: currency,
                  showSign: true,
                ),
                color: c.pnlColor(row.expectancy),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _MetricCell(
                label: 'Avg R',
                value: row.avgR == null
                    ? '—'
                    : AppFormatters.rMultiple(row.avgR!),
                color: row.avgR == null ? null : c.pnlColor(row.avgR!),
              ),
              _MetricCell(
                label: 'Max DD',
                value: row.maxDrawdown > 0
                    ? AppFormatters.money(-row.maxDrawdown, currency: currency)
                    : AppFormatters.money(0, currency: currency),
                color: row.maxDrawdown > 0 ? c.loss : null,
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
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
                color: color ?? c.textPrimary,
              ),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
