import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/glass_pill_button.dart';
import '../../core/widgets/labeled_field.dart';
import '../settings/profile_controller.dart';
import '../settings/reminders_controller.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  static const _styles = ['Scalper', 'Intraday', 'Swing', 'Positional'];

  Future<void> _openRemindersSheet(BuildContext context, WidgetRef ref) async {
    const weekdays = {
      DateTime.friday: 'Fri',
      DateTime.saturday: 'Sat',
      DateTime.sunday: 'Sun',
    };
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetCtx) => Consumer(
        builder: (ctx, sheetRef, _) {
          final settings = sheetRef.watch(remindersProvider);
          final notifier = sheetRef.read(remindersProvider.notifier);
          final formattedTime = TimeOfDay(
            hour: settings.dailyHour,
            minute: settings.dailyMinute,
          ).format(ctx);
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Journal Reminders',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Shows gentle in-app reminders on Overview when due (100% offline).',
                    style: TextStyle(fontSize: 12, color: ctx.colors.textMuted),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Daily trade log reminder'),
                    subtitle: Text('After $formattedTime if no trade logged today'),
                    value: settings.dailyEnabled,
                    onChanged: (v) =>
                        notifier.update(settings.copyWith(dailyEnabled: v)),
                  ),
                  if (settings.dailyEnabled)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: TimeOfDay(
                              hour: settings.dailyHour,
                              minute: settings.dailyMinute,
                            ),
                          );
                          if (picked == null || !ctx.mounted) return;
                          await notifier.update(
                            settings.copyWith(
                              dailyHour: picked.hour,
                              dailyMinute: picked.minute,
                            ),
                          );
                        },
                        icon: const Icon(Icons.schedule_rounded, size: 16),
                        label: Text('Time: $formattedTime'),
                      ),
                    ),
                  const Divider(height: 20),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Weekly review reminder'),
                    value: settings.weeklyEnabled,
                    onChanged: (v) =>
                        notifier.update(settings.copyWith(weeklyEnabled: v)),
                  ),
                  if (settings.weeklyEnabled)
                    Wrap(
                      spacing: 8,
                      children: weekdays.entries.map((entry) {
                        return ChoiceChip(
                          label: Text(entry.value),
                          selected: settings.weeklyWeekday == entry.key,
                          onSelected: (_) => notifier.update(
                            settings.copyWith(weeklyWeekday: entry.key),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openEditProfileSheet(
    BuildContext context,
    WidgetRef ref,
    TraderProfile profile,
  ) async {
    final nameCtrl = TextEditingController(text: profile.displayName);
    var style = profile.style;
    var avatarPath = profile.avatarPath;
    String? pickedSourcePath;
    var clearAvatar = false;
    var hasAvatar = profile.hasAvatarFile;
    var saving = false;
    String? nameError;

    try {
      await showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (sheetCtx) {
          return Consumer(
            builder: (consumerCtx, sheetRef, _) => StatefulBuilder(
              builder: (ctx, setSheetState) {
              final c = ctx.colors;
              final hasPhoto = !clearAvatar && hasAvatar && avatarPath != null;
              return SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    8,
                    20,
                    20 + MediaQuery.viewInsetsOf(ctx).bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Edit Profile',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () async {
                              try {
                                final picker = ImagePicker();
                                final picked = await picker.pickImage(
                                  source: ImageSource.gallery,
                                  maxWidth: 512,
                                  maxHeight: 512,
                                  imageQuality: 85,
                                );
                                if (picked == null || !ctx.mounted) return;
                                setSheetState(() {
                                  pickedSourcePath = picked.path;
                                  avatarPath = picked.path;
                                  clearAvatar = false;
                                  hasAvatar = true;
                                });
                              } catch (err) {
                                if (!ctx.mounted) return;
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(
                                    content: Text('Could not pick image: $err'),
                                  ),
                                );
                              }
                            },
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: c.surfaceElevated,
                                    shape: BoxShape.circle,
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: hasPhoto
                                      ? Image.file(
                                          File(avatarPath!),
                                          cacheWidth: 192,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Icon(
                                            Icons.person_rounded,
                                            size: 30,
                                            color: c.textMuted,
                                          ),
                                        )
                                      : Icon(
                                          Icons.person_rounded,
                                          size: 30,
                                          color: c.textMuted,
                                        ),
                                ),
                                Positioned(
                                  right: -2,
                                  bottom: -2,
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: c.accent,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: c.surface,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.edit_rounded,
                                      size: 13,
                                      color: Theme.of(ctx).colorScheme.onPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: LabeledField(
                              label: 'Display Name',
                              child: TextField(
                                controller: nameCtrl,
                                onChanged: (_) {
                                  if (nameError != null) {
                                    setSheetState(() => nameError = null);
                                  }
                                },
                                decoration: InputDecoration(
                                  hintText: 'Your name',
                                  errorText: nameError,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (hasPhoto) ...[
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: () => setSheetState(() {
                              clearAvatar = true;
                              pickedSourcePath = null;
                              avatarPath = null;
                              hasAvatar = false;
                            }),
                            child: Text(
                              'Remove photo',
                              style: TextStyle(color: c.loss, fontSize: 12.5),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Text(
                        'Trading Style',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: c.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _styles.map((s) {
                          final selected = style == s;
                          final reduceMotion =
                              MediaQuery.disableAnimationsOf(ctx);
                          return Semantics(
                            button: true,
                            selected: selected,
                            inMutuallyExclusiveGroup: true,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                splashFactory: NoSplash.splashFactory,
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () {
                                  if (style != s) {
                                    setSheetState(() => style = s);
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: reduceMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 140),
                                  curve: Curves.easeOutCubic,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? c.accentSoft
                                        : c.surfaceElevated,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    s,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: selected
                                          ? c.accent
                                          : c.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: GlassPillButton(
                          height: 48,
                          isLoading: saving,
                          label: 'Save Profile',
                          onPressed: saving
                              ? null
                              : () async {
                                  if (nameCtrl.text.trim().isEmpty) {
                                    setSheetState(
                                      () => nameError = 'Enter your name',
                                    );
                                    return;
                                  }
                                  setSheetState(() => saving = true);
                                  try {
                                    String? savedAvatar = avatarPath;
                                    if (!clearAvatar &&
                                        pickedSourcePath != null) {
                                      savedAvatar = await persistAvatarFile(
                                        pickedSourcePath!,
                                      );
                                    }
                                    if (!sheetCtx.mounted) return;
                                    await sheetRef
                                        .read(traderProfileProvider.notifier)
                                        .save(
                                          name: nameCtrl.text,
                                          style: style,
                                          avatarPath: savedAvatar,
                                          clearAvatar: clearAvatar,
                                        );
                                    if (sheetCtx.mounted) {
                                      Navigator.of(sheetCtx).pop();
                                    }
                                  } catch (e) {
                                    if (ctx.mounted) {
                                      setSheetState(() => saving = false);
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Could not save profile: $e',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          );
        },
      );
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 300), nameCtrl.dispose);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final profile = ref.watch(traderProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tools & Settings')),
      body: RepaintBoundary(
        child: ListView(
          scrollCacheExtent: const ScrollCacheExtent.pixels(600),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          // Profile Card (synced with Setup Wizard & Dashboard header)
          AppCard(
            onTap: () => _openEditProfileSheet(context, ref, profile),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: c.surfaceElevated,
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: profile.hasAvatarFile
                      ? Image.file(
                          File(profile.avatarPath!),
                          fit: BoxFit.cover,
                          cacheWidth: 156,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.person_rounded,
                            size: 26,
                            color: c.textMuted,
                          ),
                        )
                      : Icon(
                          Icons.person_rounded,
                          size: 26,
                          color: c.textMuted,
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${profile.style} Trader • Tap to edit',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.edit_outlined, size: 19, color: c.textMuted),
              ],
            ),
          ),
          const SizedBox(height: 14),

          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _TelegramSettingsRow(
                  icon: Icons.palette_outlined,
                  badgeColor: c.accent,
                  title: 'Appearance',
                  onTap: () => context.push('/appearance'),
                ),
                Divider(height: 1, indent: 56, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.rocket_launch_outlined,
                  badgeColor: const Color(0xFF14B8A6),
                  title: 'Setup Wizard',
                  onTap: () => context.push('/setup'),
                ),
                Divider(height: 1, indent: 56, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.notifications_outlined,
                  badgeColor: const Color(0xFFF59E0B),
                  title: 'Reminders',
                  onTap: () => _openRemindersSheet(context, ref),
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
                  icon: Icons.cloud_sync_outlined,
                  badgeColor: const Color(0xFF0EA5E9),
                  title: 'Cloud Sync & Broker APIs',
                  onTap: () => context.push('/cloud'),
                ),
                Divider(height: 1, indent: 56, color: c.border),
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
                Divider(height: 1, indent: 56, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.calculate_outlined,
                  badgeColor: const Color(0xFF06B6D4),
                  title: 'Position Size Calculator',
                  onTap: () => context.push('/calculator'),
                ),
                Divider(height: 1, indent: 56, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.psychology_outlined,
                  badgeColor: const Color(0xFF8B5CF6),
                  title: 'Psychology & Mistakes',
                  onTap: () => context.push('/psychology'),
                ),
                Divider(height: 1, indent: 56, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.menu_book_outlined,
                  badgeColor: const Color(0xFFEF4444),
                  title: 'Playbooks & Strategies',
                  onTap: () => context.push('/playbooks'),
                ),
                Divider(height: 1, indent: 56, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.label_outline_rounded,
                  badgeColor: const Color(0xFFF97316),
                  title: 'Custom Tags',
                  onTap: () => context.push('/tags'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: _TelegramSettingsRow(
              icon: Icons.info_outline_rounded,
              badgeColor: const Color(0xFF64748B),
              title: 'About, Privacy & Licenses',
              onTap: () => context.push('/about'),
            ),
          ),
        ],
        ),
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
      borderRadius: BorderRadius.circular(20),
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
