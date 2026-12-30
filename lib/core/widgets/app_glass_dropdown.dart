import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Option 1: Compact Anchored Glass Menu dropdown that replaces the oversized
/// Material [DropdownButtonFormField] popup with a compact, rounded glass card
/// anchored directly to the field.
class AppGlassDropdown<T> extends FormField<T> {
  AppGlassDropdown({
    super.key,
    required this.items,
    T? initialValue,
    T? value,
    this.onChanged,
    this.hint,
    this.isExpanded = true,
    this.maxMenuHeight = 240,
    super.validator,
    super.enabled,
  }) : super(
         initialValue: value ?? initialValue,
         builder: (field) {
           return _AppGlassDropdownBody<T>(
             field: field,
             items: items,
             onChanged: onChanged,
             hint: hint,
             isExpanded: isExpanded,
             maxMenuHeight: maxMenuHeight,
             enabled: enabled,
           );
         },
       );

  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final Widget? hint;
  final bool isExpanded;
  final double maxMenuHeight;

  @override
  FormFieldState<T> createState() => _AppGlassDropdownState<T>();
}

class _AppGlassDropdownState<T> extends FormFieldState<T> {
  @override
  void didUpdateWidget(covariant AppGlassDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextVal = widget.initialValue;
    if (nextVal != oldWidget.initialValue && nextVal != value) {
      setValue(nextVal);
    }
  }
}

class _AppGlassDropdownBody<T> extends StatefulWidget {
  const _AppGlassDropdownBody({
    required this.field,
    required this.items,
    required this.onChanged,
    required this.hint,
    required this.isExpanded,
    required this.maxMenuHeight,
    required this.enabled,
  });

  final FormFieldState<T> field;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final Widget? hint;
  final bool isExpanded;
  final double maxMenuHeight;
  final bool enabled;

  @override
  State<_AppGlassDropdownBody<T>> createState() =>
      _AppGlassDropdownBodyState<T>();
}

class _AppGlassDropdownBodyState<T> extends State<_AppGlassDropdownBody<T>> {
  final GlobalKey _anchorKey = GlobalKey();
  bool _isOpen = false;

  DropdownMenuItem<T>? get _selectedItem {
    final val = widget.field.value;
    for (final item in widget.items) {
      if (item.value == val) return item;
    }
    return null;
  }

  Future<void> _openMenu() async {
    if (!widget.enabled || widget.onChanged == null || widget.items.isEmpty) {
      return;
    }
    final renderBox =
        _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return;

    final overlay =
        Navigator.of(context).overlay?.context.findRenderObject() as RenderBox?;
    if (overlay == null) return;

    final topLeft = renderBox.localToGlobal(Offset.zero, ancestor: overlay);
    final fieldSize = renderBox.size;
    final screenSize = overlay.size;

    setState(() => _isOpen = true);

    final picked = await Navigator.of(context).push<_MenuPick<T>>(
      PageRouteBuilder<_MenuPick<T>>(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.transparent,
        transitionDuration: const Duration(milliseconds: 140),
        reverseTransitionDuration: const Duration(milliseconds: 110),
        pageBuilder: (routeCtx, anim, _) {
          return _AnchoredGlassMenuOverlay<T>(
            animation: anim,
            fieldRect: topLeft & fieldSize,
            screenSize: screenSize,
            items: widget.items,
            selectedValue: widget.field.value,
            maxMenuHeight: widget.maxMenuHeight,
          );
        },
      ),
    );

    if (mounted) {
      setState(() => _isOpen = false);
    }
    if (picked != null && picked.selected) {
      widget.field.didChange(picked.value);
      widget.onChanged?.call(picked.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final selected = _selectedItem;
    final hasError = widget.field.hasError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          key: _anchorKey,
          color: c.surfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: hasError
                  ? c.loss
                  : (_isOpen ? c.accent : Colors.transparent),
              width: hasError || _isOpen ? 1.2 : 0,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.enabled && widget.onChanged != null
                ? _openMenu
                : null,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  if (widget.isExpanded)
                    Expanded(
                      child: DefaultTextStyle(
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: selected != null
                              ? c.textPrimary
                              : c.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        child: selected?.child ??
                            widget.hint ??
                            const Text('Select'),
                      ),
                    )
                  else
                    DefaultTextStyle(
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: selected != null
                            ? c.textPrimary
                            : c.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      child: selected?.child ??
                          widget.hint ??
                          const Text('Select'),
                    ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _isOpen ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 140),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasError && widget.field.errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 6),
            child: Text(
              widget.field.errorText!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: c.loss),
            ),
          ),
      ],
    );
  }
}

class _MenuPick<T> {
  const _MenuPick(this.value) : selected = true;
  final T? value;
  final bool selected;
}

class _AnchoredGlassMenuOverlay<T> extends StatelessWidget {
  const _AnchoredGlassMenuOverlay({
    required this.animation,
    required this.fieldRect,
    required this.screenSize,
    required this.items,
    required this.selectedValue,
    required this.maxMenuHeight,
  });

  final Animation<double> animation;
  final Rect fieldRect;
  final Size screenSize;
  final List<DropdownMenuItem<T>> items;
  final T? selectedValue;
  final double maxMenuHeight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final media = MediaQuery.paddingOf(context);

    const rowHeight = 38.0;
    const verticalPadding = 12.0;
    final estimatedHeight = (items.length * rowHeight + verticalPadding)
        .clamp(48.0, maxMenuHeight);

    final spaceBelow = screenSize.height - media.bottom - fieldRect.bottom - 12;
    final spaceAbove = fieldRect.top - media.top - 12;
    final openAbove = spaceBelow < estimatedHeight && spaceAbove > spaceBelow;

    final availableHeight = openAbove ? spaceAbove : spaceBelow;
    final menuHeight = estimatedHeight.clamp(
      48.0,
      availableHeight.clamp(48.0, maxMenuHeight),
    );

    final top = openAbove
        ? (fieldRect.top - menuHeight - 6).clamp(
            media.top + 8,
            screenSize.height - menuHeight - 8,
          )
        : (fieldRect.bottom + 6).clamp(
            media.top + 8,
            screenSize.height - menuHeight - media.bottom - 8,
          );

    final width = fieldRect.width.clamp(140.0, screenSize.width - 24);
    final left = fieldRect.left.clamp(
      12.0,
      (screenSize.width - width - 12).clamp(12.0, screenSize.width),
    );

    final glassBg = isDark
        ? (c.background == Colors.black ? c.surface : const Color(0xFF171A21))
        : c.surface;
    final glassBorder = isDark ? c.border.withValues(alpha: 0.95) : c.border;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
        Positioned(
          left: left,
          top: top,
          width: width,
          child: FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: ScaleTransition(
              alignment: openAbove ? Alignment.bottomCenter : Alignment.topCenter,
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  constraints: BoxConstraints(maxHeight: menuHeight),
                  decoration: BoxDecoration(
                    color: glassBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: glassBorder, width: 0.9),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withValues(alpha: 0.52)
                            : const Color(0xFF0F172A).withValues(alpha: 0.12),
                        blurRadius: isDark ? 20 : 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final item in items)
                            _MenuRow<T>(
                              item: item,
                              selected: item.value == selectedValue,
                              onTap: () => Navigator.of(
                                context,
                              ).pop(_MenuPick<T>(item.value)),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuRow<T> extends StatelessWidget {
  const _MenuRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final DropdownMenuItem<T> item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: selected ? c.capsuleActiveFill : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.enabled ? onTap : null,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Expanded(
                child: DefaultTextStyle(
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? c.accent : c.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: item.child,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                Icon(Icons.check_rounded, size: 16, color: c.accent),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
