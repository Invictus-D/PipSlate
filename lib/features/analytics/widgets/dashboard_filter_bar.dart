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

    final navbarBg = isDark
        ? (c.background == Colors.black ? c.surface : const Color(0xFF171A21))
        : c.surface;
    final navbarBorder = isDark ? c.border.withValues(alpha: 0.9) : c.border;

    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: CompactCapsuleSwitcher<DashboardTimeframe>(
                height: 36,
                useBlur: blur,
                elevated: true,
                showBorder: true,
                backgroundColor: navbarBg,
                borderColor: navbarBorder,
                fontSize: 11.5,
                segmentPadding: const EdgeInsets.symmetric(horizontal: 3),
                segments: const [
                  CapsuleSegment(value: DashboardTimeframe.day, label: '1D'),
                  CapsuleSegment(value: DashboardTimeframe.d7, label: '1W'),
                  CapsuleSegment(value: DashboardTimeframe.d30, label: '1M'),
                  CapsuleSegment(value: DashboardTimeframe.year, label: '1Y'),
                  CapsuleSegment(value: DashboardTimeframe.all, label: 'ALL'),
                ],
                selected: filter.timeframe,
                onChanged: notifier.setTimeframe,
              ),
            ),
          ),
          const SizedBox(width: 4),
          _CapsuleBarAction(
            icon: Icons.tune_rounded,
            tooltip: 'More filters',
            label: filter.extraFilterCount > 0
                ? '${filter.extraFilterCount}'
                : null,
            backgroundColor: filter.extraFilterCount > 0
                ? activeChipBg
                : navbarBg,
            borderColor: filter.extraFilterCount > 0
                ? activeChipFg.withValues(alpha: 0.45)
                : navbarBorder,
            foregroundColor: filter.extraFilterCount > 0
                ? activeChipFg
                : c.textPrimary,
            onTap: () {
              HapticFeedback.selectionClick();
              _openExtraFiltersSheet(context, ref);
            },
          ),
          if (filter.hasAnyFilter) ...[
            const SizedBox(width: 4),
            _CapsuleBarAction(
              icon: Icons.refresh_rounded,
              tooltip: 'Reset filters',
              backgroundColor: c.lossSoft,
              borderColor: c.loss.withValues(alpha: 0.35),
              foregroundColor: c.loss,
              onTap: () {
                HapticFeedback.selectionClick();
                notifier.resetAll();
                ref.read(activeAccountIdProvider.notifier).select(null);
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _CapsuleBarAction extends StatelessWidget {
  const _CapsuleBarAction({
    required this.icon,
    required this.tooltip,
    required this.backgroundColor,
    required this.borderColor,
    required this.foregroundColor,
    required this.onTap,
    this.label,
  });

  final IconData icon;
  final String tooltip;
  final String? label;
  final Color backgroundColor;
  final Color borderColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasLabel = label != null && label!.isNotEmpty;
    return Tooltip(
      message: tooltip,
      child: BlurPill(
        sigma: 0,
        elevated: true,
        showBorder: true,
        borderColor: borderColor,
        backgroundColor: backgroundColor,
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: foregroundColor),
                  if (hasLabel) ...[
                    const SizedBox(width: 3),
                    Text(
                      label!,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: foregroundColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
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
      useSafeArea: true,
      isScrollControlled: true,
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
                  style: Theme.of(ctx).textTheme.titleMedium,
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
                  subtitle: Text(
                    acc.broker != null && acc.broker!.isNotEmpty
                        ? '${acc.broker!} · ${acc.currency}'
                        : '${acc.marketType.toUpperCase()} · ${acc.currency}',
                  ),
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
    final activeName = activeId == null
        ? 'All Accounts'
        : accounts
                  .where((a) => a.id == activeId)
                  .map((a) => '${a.name} · ${a.currency}')
                  .firstOrNull ??
              'All Accounts';

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlurPill(
      sigma: 0,
      elevated: true,
      showBorder: true,
      backgroundColor: isDark
          ? (c.background == Colors.black ? c.surface : const Color(0xFF171A21))
          : c.surface,
      borderColor: isDark ? c.border.withValues(alpha: 0.9) : c.border,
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
