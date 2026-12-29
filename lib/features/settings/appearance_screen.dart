import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/compact_capsule_switcher.dart';
import 'theme_controller.dart';
import 'widgets/accent_swatch_row.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final themeMode = ref.watch(themeModeProvider);
    final accent = ref.watch(accentColorProvider);
    final dockBlur = ref.watch(dockBlurProvider);
    final amoledDark = ref.watch(amoledDarkProvider);
    final topInset = MediaQuery.paddingOf(context).top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Appearance'),
        backgroundColor: dockBlur ? Colors.transparent : c.background,
        flexibleSpace: dockBlur
            ? ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: ColoredBox(
                    color: c.background.withValues(alpha: 0.72),
                  ),
                ),
              )
            : null,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset + 12, 16, 40),
        children: [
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
                            'Theme Mode',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            switch (themeMode) {
                              ThemeMode.dark =>
                                amoledDark ? 'AMOLED dark' : 'Dark',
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
                CompactCapsuleSwitcher<ThemeMode>(
                  height: 38,
                  useBlur: dockBlur,
                  segments: const [
                    CapsuleSegment(
                      value: ThemeMode.dark,
                      label: 'Dark',
                      icon: Icons.dark_mode_outlined,
                    ),
                    CapsuleSegment(
                      value: ThemeMode.light,
                      label: 'Light',
                      icon: Icons.light_mode_outlined,
                    ),
                    CapsuleSegment(
                      value: ThemeMode.system,
                      label: 'System',
                      icon: Icons.brightness_auto_outlined,
                    ),
                  ],
                  selected: themeMode,
                  onChanged: (mode) =>
                      ref.read(themeModeProvider.notifier).setMode(mode),
                ),
                const SizedBox(height: 18),
                Divider(height: 1, color: c.border),
                const SizedBox(height: 16),
                // Accent Color Chooser right below Dark / Light / System toggle
                AccentSwatchRow(
                  selected: accent,
                  onChanged: (next) =>
                      ref.read(accentColorProvider.notifier).setAccent(next),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('AMOLED dark'),
              subtitle: const Text('Pure black background for OLED screens'),
              value: amoledDark,
              onChanged: ref.read(amoledDarkProvider.notifier).setEnabled,
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Floating bar blur'),
              subtitle: const Text('Turn off for a solid background'),
              value: dockBlur,
              onChanged: ref.read(dockBlurProvider.notifier).setEnabled,
            ),
          ),
        ],
      ),
    );
  }
}
