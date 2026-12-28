import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../settings/theme_controller.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final themeMode = ref.watch(themeModeProvider);

    const plannedTools = <(IconData, String, String)>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Tools & Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        children: [
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Floating bar blur'),
            subtitle: const Text('Turn off for a solid background'),
            value: ref.watch(dockBlurProvider),
            onChanged: ref.read(dockBlurProvider.notifier).setEnabled,
          ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      themeMode == ThemeMode.light
                          ? Icons.light_mode_rounded
                          : themeMode == ThemeMode.system
                          ? Icons.brightness_auto_rounded
                          : Icons.dark_mode_rounded,
                      color: c.accent,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Appearance',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            switch (themeMode) {
                              ThemeMode.dark => 'AMOLED dark',
                              ThemeMode.light => 'Light',
                              ThemeMode.system => 'Follow device',
                            },
                            style: TextStyle(fontSize: 12, color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 4),
                      ),
                    ),
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_outlined, size: 16),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_outlined, size: 16),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto_outlined, size: 16),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (s) =>
                        ref.read(themeModeProvider.notifier).setMode(s.first),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Active Phase 3 tool: Full Analytics & Breakdowns.
          AppCard(
            onTap: () => context.go('/analytics'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.analytics_outlined, size: 20, color: c.accent),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Analytics & Breakdowns',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textMuted),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Active Phase 8 tool: Auth, Cloud Sync & Broker APIs.
          AppCard(
            onTap: () => context.push('/cloud'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.cloud_sync_outlined, size: 20, color: c.accent),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Cloud Sync & Broker APIs',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textMuted),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Active Phase 7 tool: Import, Export & Local Backups.
          AppCard(
            onTap: () => context.push('/data-io'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.import_export_rounded, size: 20, color: c.accent),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Import, Export & Backup',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textMuted),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Active Phase 6 tools: Accounts & Risk Limits + Position Calculator.
          AppCard(
            onTap: () => context.push('/accounts'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                  color: c.accent,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Accounts & Risk Limits',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textMuted),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            onTap: () => context.push('/calculator'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.calculate_outlined, size: 20, color: c.accent),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Position Size Calculator',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textMuted),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Active Phase 5 tools: Psychology & Playbooks.
          AppCard(
            onTap: () => context.push('/psychology'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.psychology_outlined, size: 20, color: c.accent),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Psychology & Mistakes',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textMuted),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            onTap: () => context.push('/playbooks'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.menu_book_outlined, size: 20, color: c.accent),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Playbooks & Strategies',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textMuted),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Active Phase 2 tool: Custom Tags Manager.
          AppCard(
            onTap: () => context.push('/tags'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.label_outline_rounded, size: 20, color: c.accent),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Custom Tags',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textMuted),
              ],
            ),
          ),
          const SizedBox(height: 16),

          for (final item in plannedTools) ...[
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Icon(item.$1, size: 20, color: c.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.$2,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceElevated,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.$3,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: c.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
