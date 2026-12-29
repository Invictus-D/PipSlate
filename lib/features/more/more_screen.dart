import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../settings/profile_controller.dart';
import '../settings/theme_controller.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  static const _styles = ['Scalper', 'Intraday', 'Swing', 'Positional'];

  Future<void> _openEditProfileSheet(
    BuildContext context,
    WidgetRef ref,
    TraderProfile profile,
  ) async {
    final nameCtrl = TextEditingController(text: profile.displayName);
    var style = profile.style;
    var avatarPath = profile.avatarPath;
    var clearAvatar = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final c = ctx.colors;
            final hasPhoto =
                !clearAvatar &&
                avatarPath != null &&
                avatarPath!.isNotEmpty &&
                File(avatarPath!).existsSync();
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
                              if (picked == null) return;
                              final saved = await persistAvatarFile(picked.path);
                              if (!ctx.mounted) return;
                              setSheetState(() {
                                avatarPath = saved;
                                clearAvatar = false;
                              });
                            } catch (_) {}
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
                                        fit: BoxFit.cover,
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
                          child: TextField(
                            controller: nameCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Your name',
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
                            avatarPath = null;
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
                        return ChoiceChip(
                          label: Text(s),
                          selected: selected,
                          onSelected: (_) => setSheetState(() => style = s),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          await ref.read(traderProfileProvider.notifier).save(
                                name: nameCtrl.text,
                                style: style,
                                avatarPath: avatarPath,
                                clearAvatar: clearAvatar,
                              );
                          if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                        },
                        child: const Text('Save Profile'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    nameCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final profile = ref.watch(traderProfileProvider);
    final dockBlur = ref.watch(dockBlurProvider);
    final topInset = MediaQuery.paddingOf(context).top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Tools & Settings'),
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
                          cacheHeight: 156,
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
                Divider(height: 1, indent: 58, color: c.border),
                _TelegramSettingsRow(
                  icon: Icons.rocket_launch_outlined,
                  badgeColor: const Color(0xFF14B8A6),
                  title: 'Setup Wizard',
                  onTap: () => context.push('/setup'),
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
                  onTap: () {
                    if (context.canPop()) context.pop();
                    context.go('/analytics');
                  },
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
