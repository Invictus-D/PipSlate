import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/color_utils.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/glass_pill_button.dart';
import '../../core/widgets/labeled_field.dart';
import '../trades/application/tags_controller.dart';
import '../trades/domain/trade_models.dart';

/// Phase 2 Custom Tags Manager: create, rename, color-code, and delete tags.
class TagsScreen extends ConsumerStatefulWidget {
  const TagsScreen({super.key});

  @override
  ConsumerState<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends ConsumerState<TagsScreen> {
  String _search = '';
  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref, {
    TagModel? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var selectedHex = existing?.colorHex ?? kTagPaletteHex.first;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final c = ctx.colors;
          return AlertDialog(
            scrollable: true,
            title: Text(existing == null ? 'New Custom Tag' : 'Edit Tag'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabeledField(
                  label: 'Tag Name',
                  child: TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'e.g. A+ Setup, Expiry Day',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Color',
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: kTagPaletteHex.map((hex) {
                    final color = parseHexColor(hex);
                    final isSelected =
                        selectedHex.toUpperCase() == hex.toUpperCase();
                    return InkWell(
                      onTap: () => setDialogState(() => selectedHex = hex),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: c.textPrimary, width: 2.5)
                              : null,
                        ),
                        child: isSelected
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
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(false),
                child: const Text('Cancel'),
              ),
              GlassPillButton(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                label: existing == null ? 'Create' : 'Save',
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  Navigator.of(dialogCtx).pop(true);
                },
              ),
            ],
          );
        },
      ),
    );

    if (saved == true) {
      final name = nameCtrl.text.trim();
      if (name.isNotEmpty) {
        final actions = ref.read(tagsActionsProvider);
        try {
          if (existing == null) {
            await actions.create(name: name, colorHex: selectedHex);
          } else {
            await actions.update(
              existing.copyWith(name: name, colorHex: selectedHex),
            );
          }
        } on StateError catch (err) {
          if (context.mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(err.message)));
          }
        }
      }
    }
    Future<void>.delayed(const Duration(milliseconds: 300), nameCtrl.dispose);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TagModel tag,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Tag?'),
        content: Text(
          'Remove "${tag.name}" from all trades? Trades themselves will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.colors.loss,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(tagsActionsProvider).delete(tag.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tagsAsync = ref.watch(tagsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tags'),
        actions: [
          IconButton(
            tooltip: 'Create Tag',
            onPressed: () => _openEditor(context, ref),
            icon: Icon(Icons.add_circle_outline_rounded, color: c.accent),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: tagsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Text('Error: $err', style: TextStyle(color: c.loss)),
        ),
        data: (tags) {
          if (tags.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.label_outline_rounded,
                      size: 48,
                      color: c.textMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No tags yet',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Create custom color-coded tags to slice and filter your trades.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textMuted),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: c.accent,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                      ),
                      onPressed: () => _openEditor(context, ref),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create Tag'),
                    ),
                  ],
                ),
              ),
            );
          }

          final results = tags
              .where((tag) => tag.name.toLowerCase().contains(_search))
              .toList();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
            itemCount: results.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search tags',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onChanged: (value) =>
                          setState(() => _search = value.trim().toLowerCase()),
                    ),
                    if (results.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('No matching tags'),
                      ),
                  ],
                );
              }
              final tag = results[index - 1];
              final color = parseHexColor(tag.colorHex);
              return AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                onTap: () => _openEditor(context, ref, existing: tag),
                child: Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        tag.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Rename / Recolor',
                      onPressed: () => _openEditor(context, ref, existing: tag),
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: c.textSecondary,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete Tag',
                      onPressed: () => _confirmDelete(context, ref, tag),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: c.loss,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: c.accent,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        onPressed: () => _openEditor(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Tag'),
      ),
    );
  }
}
