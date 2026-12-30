import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../analytics/application/analytics_controller.dart';
import '../../risk/application/risk_controller.dart';
import '../../risk/domain/risk_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/trade_math.dart';
import '../application/tags_controller.dart';
import '../application/trades_controller.dart';
import '../domain/trade_filters.dart';
import '../domain/trade_models.dart';
import '../../../core/widgets/glass_pill_button.dart';

/// Comprehensive Phase 2 Filter & Sort bottom sheet covering Date Range,
/// Account, Market/Segment, Direction, Outcome, Status, Setup, Tags, and Sort.
class TradeFilterSheet extends ConsumerWidget {
  const TradeFilterSheet({super.key});

  static Future<void> open(BuildContext context) {
    final c = context.colors;
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        builder: (_, controller) => _SheetContent(scrollController: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => const SizedBox.shrink();
}

class _SheetContent extends ConsumerWidget {
  const _SheetContent({required this.scrollController});

  final ScrollController scrollController;

  Future<void> _pickDateRange(
    BuildContext context,
    WidgetRef ref,
    TradeFilterState filter,
  ) async {
    final now = DateTime.now();
    final firstDate = DateTime(2015);
    final lastDate = DateTime(now.year + 2);
    DateTime clampDate(DateTime d) {
      if (d.isBefore(firstDate)) return firstDate;
      if (d.isAfter(lastDate)) return lastDate;
      return d;
    }

    final picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: (filter.startDate != null && filter.endDate != null)
          ? DateTimeRange(
              start: clampDate(filter.startDate!),
              end: clampDate(filter.endDate!),
            )
          : null,
    );
    if (picked == null || !context.mounted) return;
    ref
        .read(tradeFilterProvider.notifier)
        .setDateRange(picked.start, picked.end);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(tradeFilterProvider);
    final activeAcc = filter.accountId ?? ref.watch(activeAccountIdProvider);
    final notifier = ref.read(tradeFilterProvider.notifier);
    final accounts =
        ref.watch(accountsStreamProvider).value ?? const <AccountModel>[];
    final tags = ref.watch(tagsStreamProvider).value ?? const <TagModel>[];
    final setups = ref.watch(availableSetupsProvider);
    final resultCount = ref.watch(filteredTradesProvider).length;

    void selectAccount(String? id) {
      notifier.setAccount(id);
      ref.read(activeAccountIdProvider.notifier).select(id);
      ref.read(dashboardFilterProvider.notifier).setAccount(id);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Filters & Sort',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed:
                    filter.hasActiveFilters ||
                        filter.hasNonDefaultSort ||
                        activeAcc != null
                    ? () {
                        notifier.reset();
                        ref.read(activeAccountIdProvider.notifier).select(null);
                        ref
                            .read(dashboardFilterProvider.notifier)
                            .setAccount(null);
                      }
                    : null,
                child: const Text('Reset All'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              // Sort order.
              const _SectionTitle('Sort By'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: TradeSortBy.values.map((mode) {
                  return ChoiceChip(
                    label: Text(mode.label),
                    selected: filter.sortBy == mode,
                    onSelected: (_) => notifier.setSort(mode),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Entry date range.
              const _SectionTitle('Entry Date Range'),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDateRange(context, ref, filter),
                      icon: const Icon(Icons.date_range_rounded, size: 18),
                      label: Text(
                        (filter.startDate != null && filter.endDate != null)
                            ? '${AppFormatters.shortDate(filter.startDate!)} – ${AppFormatters.shortDate(filter.endDate!)}'
                            : 'Select date range',
                      ),
                    ),
                  ),
                  if (filter.startDate != null || filter.endDate != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Clear dates',
                      onPressed: () => notifier.setDateRange(null, null),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),

              // Account (synced with GlobalAccountPill).
              if (accounts.isNotEmpty) ...[
                const _SectionTitle('Account'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('All Accounts'),
                      selected: activeAcc == null,
                      onSelected: (_) => selectAccount(null),
                    ),
                    for (final acc in accounts)
                      ChoiceChip(
                        label: Text(acc.name),
                        selected: activeAcc == acc.id,
                        onSelected: (_) => selectAccount(
                          activeAcc == acc.id ? null : acc.id,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
              ],

              // Market / Segment.
              const _SectionTitle('Market / Segment'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: TradeMarket.supported.map((m) {
                  return FilterChip(
                    label: Text(m.label),
                    selected: filter.markets.contains(m),
                    onSelected: (_) => notifier.toggleMarket(m),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Direction & Status.
              const _SectionTitle('Direction'),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: filter.direction == null,
                    onSelected: (_) => notifier.setDirection(null),
                  ),
                  ChoiceChip(
                    label: const Text('Long'),
                    selected: filter.direction == TradeDirection.long,
                    onSelected: (_) => notifier.setDirection(
                      filter.direction == TradeDirection.long
                          ? null
                          : TradeDirection.long,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('Short'),
                    selected: filter.direction == TradeDirection.short,
                    onSelected: (_) => notifier.setDirection(
                      filter.direction == TradeDirection.short
                          ? null
                          : TradeDirection.short,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const _SectionTitle('Outcome'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: TradeOutcomeFilter.values.map((o) {
                  return ChoiceChip(
                    label: Text(o.label),
                    selected: filter.outcome == o,
                    onSelected: (_) => notifier.setOutcome(o),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              const _SectionTitle('Status'),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: filter.status == null,
                    onSelected: (_) => notifier.setStatus(null),
                  ),
                  ChoiceChip(
                    label: const Text('Open'),
                    selected: filter.status == TradeStatus.open,
                    onSelected: (_) => notifier.setStatus(
                      filter.status == TradeStatus.open
                          ? null
                          : TradeStatus.open,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('Closed'),
                    selected: filter.status == TradeStatus.closed,
                    onSelected: (_) => notifier.setStatus(
                      filter.status == TradeStatus.closed
                          ? null
                          : TradeStatus.closed,
                    ),
                  ),
                ],
              ),

              if (setups.isNotEmpty) ...[
                const SizedBox(height: 20),
                const _SectionTitle('Setup / Playbook'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Any Setup'),
                      selected: filter.setup == null,
                      onSelected: (_) => notifier.setSetup(null),
                    ),
                    for (final s in setups)
                      ChoiceChip(
                        label: Text(s),
                        selected: filter.setup == s,
                        onSelected: (_) =>
                            notifier.setSetup(filter.setup == s ? null : s),
                      ),
                  ],
                ),
              ],

              if (tags.isNotEmpty) ...[
                const SizedBox(height: 20),
                const _SectionTitle('Tags'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tags.map((tag) {
                    final color = parseHexColor(tag.colorHex);
                    final selected = filter.tagIds.contains(tag.id);
                    return FilterChip(
                      avatar: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      label: Text(tag.name),
                      selected: selected,
                      onSelected: (_) => notifier.toggleTag(tag.id),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: SizedBox(
              width: double.infinity,
              child: GlassPillButton(
                height: 48,
                label:
                    'Show $resultCount ${resultCount == 1 ? 'Trade' : 'Trades'}',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: context.colors.textMuted,
        ),
      ),
    );
  }
}
