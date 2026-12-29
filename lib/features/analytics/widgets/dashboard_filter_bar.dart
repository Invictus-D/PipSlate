import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/trade_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/widgets/blur_pill.dart';
import '../../../core/widgets/compact_capsule_switcher.dart';
import '../../risk/application/risk_controller.dart';
import '../../settings/theme_controller.dart';
import '../../trades/application/tags_controller.dart';
import '../../trades/application/trades_controller.dart';
import '../../trades/domain/trade_models.dart';
import '../application/analytics_controller.dart';
import '../domain/analytics_engine.dart';

/// Shared global filter bar for Dashboard & Analytics screens.
/// Syncs timeframe, account, market, tag, and setup/strategy filters.
class GlobalAnalyticsFilterBar extends ConsumerWidget {
  const GlobalAnalyticsFilterBar({super.key});

  void _openExtraFiltersSheet(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _ExtraFiltersContent(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final blur = ref.watch(dockBlurProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filter = ref.watch(dashboardFilterProvider);
    final notifier = ref.read(dashboardFilterProvider.notifier);
    final activeChipBg = c.capsuleActiveFill;
    final activeChipFg = c.capsuleActiveText;

    return Column(
      children: [
        CompactCapsuleSwitcher<DashboardTimeframe>(
          maxWidth: 228,
          height: 36,
          useBlur: blur,
          elevated: true,
          fontSize: 12.5,
          segments: const [
            CapsuleSegment(value: DashboardTimeframe.day, label: '1D'),
            CapsuleSegment(value: DashboardTimeframe.d7, label: '1W'),
            CapsuleSegment(value: DashboardTimeframe.d30, label: '1M'),
            CapsuleSegment(value: DashboardTimeframe.year, label: '1Y'),
          ],
          selected: filter.timeframe,
          onChanged: notifier.setTimeframe,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 32,
          child: Align(
            alignment: Alignment.centerLeft,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final tf in [
                    DashboardTimeframe.all,
                    DashboardTimeframe.mtd,
                    DashboardTimeframe.ytd,
                  ]) ...[
                    BlurPill(
                      sigma: 0,
                      showBorder: false,
                      backgroundColor: filter.timeframe == tf
                          ? activeChipBg
                          : (isDark && blur ? c.blurFill : c.surfaceElevated),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      onTap: () {
                        if (filter.timeframe != tf) {
                          HapticFeedback.selectionClick();
                        }
                        notifier.setTimeframe(tf);
                      },
                      child: Text(
                        tf.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: filter.timeframe == tf
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: filter.timeframe == tf
                              ? activeChipFg
                              : c.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  BlurPill(
                    sigma: 0,
                    showBorder: false,
                    backgroundColor: filter.extraFilterCount > 0
                        ? activeChipBg
                        : (isDark && blur ? c.blurFill : c.surfaceElevated),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _openExtraFiltersSheet(context, ref);
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 13,
                          color: filter.extraFilterCount > 0
                              ? activeChipFg
                              : c.textPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          filter.extraFilterCount > 0
                              ? 'More (${filter.extraFilterCount})'
                              : 'More',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: filter.extraFilterCount > 0
                                ? activeChipFg
                                : c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (filter.hasAnyFilter) ...[
                    const SizedBox(width: 6),
                    BlurPill(
                      sigma: 0,
                      showBorder: false,
                      backgroundColor: c.lossSoft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        notifier.resetAll();
                        ref.read(activeAccountIdProvider.notifier).select(null);
                      },
                      child: Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: c.loss,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Reusable frosted BlurPill account picker synced with [dashboardFilterProvider].
class GlobalAccountPill extends ConsumerWidget {
  const GlobalAccountPill({super.key});

  void _openAccountSheet(
    BuildContext context,
    WidgetRef ref,
    List<AccountItem> accounts,
    String? activeId,
  ) {
    final c = context.colors;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                child: Text(
                  'Select Account',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.layers_outlined),
                title: Text(
                  accounts.map((a) => a.currency).toSet().length > 1
                      ? 'Default account (mixed currencies)'
                      : 'All Accounts',
                ),
                trailing: activeId == null
                    ? Icon(Icons.check_rounded, color: c.accent)
                    : null,
                onTap: () {
                  ref.read(dashboardFilterProvider.notifier).setAccount(null);
                  ref.read(activeAccountIdProvider.notifier).select(null);
                  Navigator.of(ctx).pop();
                },
              ),
              for (final acc in accounts)
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet_outlined),
                  title: Text(acc.name),
                  subtitle: acc.broker != null ? Text(acc.broker!) : null,
                  trailing: activeId == acc.id
                      ? Icon(Icons.check_rounded, color: c.accent)
                      : null,
                  onTap: () {
                    ref
                        .read(dashboardFilterProvider.notifier)
                        .setAccount(acc.id);
                    ref.read(activeAccountIdProvider.notifier).select(acc.id);
                    Navigator.of(ctx).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final liveAccounts = ref.watch(accountsStreamProvider).value;
    final accounts = liveAccounts != null
        ? liveAccounts
              .map(
                (a) => AccountItem(
                  id: a.id,
                  name: a.name,
                  marketType: a.marketType,
                  broker: a.broker,
                  currency: a.currency,
                  startingBalance: a.startingBalance,
                ),
              )
              .toList()
        : (ref.watch(bootstrapProvider).value ?? const <AccountItem>[]);
    final activeId = ref.watch(reportingAccountProvider);
    final blur = ref.watch(dockBlurProvider);
    final activeName = activeId == null
        ? 'All Accounts'
        : accounts
                  .where((a) => a.id == activeId)
                  .map((a) => '${a.name} · ${a.currency}')
                  .firstOrNull ??
              'All Accounts';

    return BlurPill(
      sigma: blur ? 24 : 0,
      showBorder: false,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      onTap: () => _openAccountSheet(context, ref, accounts, activeId),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              activeName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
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
    );
  }
}

class _ExtraFiltersContent extends ConsumerWidget {
  const _ExtraFiltersContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final filter = ref.watch(dashboardFilterProvider);
    final notifier = ref.read(dashboardFilterProvider.notifier);
    final tags = ref.watch(tagsStreamProvider).value ?? const <TagModel>[];
    final setups = ref.watch(availableSetupsProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Dashboard Filters',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: filter.extraFilterCount > 0
                      ? notifier.resetExtras
                      : null,
                  child: const Text('Clear'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Market / Segment',
              style: TextStyle(fontSize: 12, color: c.textMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: filter.market == null,
                  onSelected: (_) => notifier.setMarket(null),
                ),
                for (final m in TradeMarket.supported)
                  ChoiceChip(
                    label: Text(m.label),
                    selected: filter.market == m,
                    onSelected: (_) =>
                        notifier.setMarket(filter.market == m ? null : m),
                  ),
              ],
            ),
            if (setups.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Strategy / Setup',
                style: TextStyle(fontSize: 12, color: c.textMuted),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Any'),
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
              const SizedBox(height: 16),
              Text('Tag', style: TextStyle(fontSize: 12, color: c.textMuted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Any'),
                    selected: filter.tagId == null,
                    onSelected: (_) => notifier.setTag(null),
                  ),
                  for (final tag in tags)
                    ChoiceChip(
                      avatar: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: parseHexColor(tag.colorHex),
                          shape: BoxShape.circle,
                        ),
                      ),
                      label: Text(tag.name),
                      selected: filter.tagId == tag.id,
                      onSelected: (_) => notifier.setTag(
                        filter.tagId == tag.id ? null : tag.id,
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Done',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
