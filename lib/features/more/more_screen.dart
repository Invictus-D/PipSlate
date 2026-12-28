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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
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
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _TelegramSettingsRow(
                  icon: Icons.analytics_outlined,
                  badgeColor: const Color(0xFF3B82F6),
                  title: 'Analytics & Breakdowns',
                  onTap: () => context.go('/analytics'),
                ),
                Divider(height: 1, indent: 58, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.cloud_sync_outlined,
                  badgeColor: const Color(0xFF0EA5E9),
                  title: 'Cloud Sync & Broker APIs',
                  onTap: () => context.push('/cloud'),
                ),
                Divider(height: 1, indent: 58, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.import_export_rounded,
                  badgeColor: const Color(0xFF10B981),
                  title: 'Import, Export & Backup',
                  onTap: () => context.push('/data-io'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _TelegramSettingsRow(
                  icon: Icons.account_balance_wallet_outlined,
                  badgeColor: const Color(0xFFF59E0B),
                  title: 'Accounts & Risk Limits',
                  onTap: () => context.push('/accounts'),
                ),
                Divider(height: 1, indent: 58, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.calculate_outlined,
                  badgeColor: const Color(0xFF06B6D4),
                  title: 'Position Size Calculator',
                  onTap: () => context.push('/calculator'),
                ),
                Divider(height: 1, indent: 58, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.psychology_outlined,
                  badgeColor: const Color(0xFF8B5CF6),
                  title: 'Psychology & Mistakes',
                  onTap: () => context.push('/psychology'),
                ),
                Divider(height: 1, indent: 58, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.menu_book_outlined,
                  badgeColor: const Color(0xFFEF4444),
                  title: 'Playbooks & Strategies',
                  onTap: () => context.push('/playbooks'),
                ),
                Divider(height: 1, indent: 58, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.label_outline_rounded,
                  badgeColor: const Color(0xFFF97316),
                  title: 'Custom Tags',
                  onTap: () => context.push('/tags'),
                ),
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

class _TelegramSettingsRow extends StatelessWidget {
  const _TelegramSettingsRow({
    required this.icon,
    required this.badgeColor,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color badgeColor;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 17, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.textMuted),
          ],
        ),
      ),
    );
  }
}
