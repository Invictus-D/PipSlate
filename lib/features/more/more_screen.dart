import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../settings/theme_controller.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    const plannedTools = [
      (Icons.analytics_outlined, 'Analytics Breakdowns', 'Phase 3'),
      (Icons.psychology_outlined, 'Psychology & Mistakes', 'Phase 5'),
      (Icons.menu_book_outlined, 'Playbooks & Strategies', 'Phase 5'),
      (Icons.calculate_outlined, 'Position Size Calculator', 'Phase 6'),
      (
        Icons.account_balance_wallet_outlined,
        'Accounts & Risk Limits',
        'Phase 6',
      ),
      (
        Icons.upload_file_outlined,
        'CSV / Excel Import & PDF Export',
        'Phase 7',
      ),
      (Icons.cloud_sync_outlined, 'Auth, Cloud Sync & Broker APIs', 'Phase 8'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Tools & Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        children: [
          AppCard(
            onTap: () => ref.read(themeModeProvider.notifier).toggle(),
            child: Row(
              children: [
                Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: c.accent,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Appearance',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        isDark
                            ? 'Dark Fintech Terminal (Default)'
                            : 'Minimalist Light Journal',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: isDark,
                  onChanged: (_) =>
                      ref.read(themeModeProvider.notifier).toggle(),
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
