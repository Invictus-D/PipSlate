import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'blur_pill.dart';

/// Descriptor for one option inside [CompactCapsuleSwitcher].
class CapsuleSegment<T> {
  const CapsuleSegment({
    required this.value,
    required this.label,
    this.icon,
    this.activeColor,
    this.activeBackgroundColor,
  });

  final T value;
  final String label;
  final IconData? icon;
  final Color? activeColor;
  final Color? activeBackgroundColor;
}

/// Borderless slim animated capsule switcher matching the Telegram floating
/// glass dock. Avoids Material `TextButton` 48dp tap-target bloat so single-line
/// switchers stay compact (`38dp` outer / `32dp` inner capsule by default).
class CompactCapsuleSwitcher<T> extends StatelessWidget {
  const CompactCapsuleSwitcher({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.slidePosition,
    this.slideAnimation,
    this.height = 38,
    this.maxWidth,
    this.useBlur = false,
    this.elevated = false,
    this.showBorder = false,
    this.backgroundColor,
    this.borderColor,
    this.activeColor,
    this.activeBackgroundColor,
    this.fontSize = 12.5,
    this.outerPadding = const EdgeInsets.all(3),
    this.segmentPadding = const EdgeInsets.symmetric(horizontal: 6),
  });

  final List<CapsuleSegment<T>> segments;
  final T selected;
  final ValueChanged<T>? onChanged;
  final double? slidePosition;
  final Animation<double>? slideAnimation;
  final double height;
  final double? maxWidth;
  final bool useBlur;
  final bool elevated;
  final bool showBorder;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? activeColor;
  final Color? activeBackgroundColor;
  final double fontSize;
  final EdgeInsets outerPadding;
  final EdgeInsets segmentPadding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedIndex = segments
        .indexWhere((s) => s.value == selected)
        .clamp(0, segments.isEmpty ? 0 : segments.length - 1);
    final hasSelection = segments.any((s) => s.value == selected);
    final activeSeg = hasSelection ? segments[selectedIndex] : null;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final innerHeight = (height - outerPadding.vertical).clamp(24.0, 64.0);
    final capsuleColor =
        activeSeg?.activeBackgroundColor ??
        activeBackgroundColor ??
        c.capsuleActiveFill;
    final defaultBg = elevated
        ? (isDark
              ? (c.background == Colors.black
                    ? c.surface
                    : const Color(0xFF171A21))
              : c.surface)
        : c.surfaceElevated;
    final defaultBorder = isDark
        ? c.border.withValues(alpha: 0.9)
        : c.border;
    final maxIndex = segments.isEmpty ? 0 : segments.length - 1;
    final clampedSlide = slidePosition == null
        ? null
        : (slidePosition!.isFinite
              ? slidePosition!.clamp(0.0, maxIndex.toDouble())
              : selectedIndex.toDouble());
    final capsule = DecoratedBox(
      decoration: BoxDecoration(
        color: capsuleColor,
        borderRadius: BorderRadius.circular(999),
      ),
    );
    final pillContent = BlurPill(
      sigma: 0,
      elevated: elevated,
      showBorder: showBorder,
      borderColor: borderColor ?? defaultBorder,
      backgroundColor: backgroundColor ?? defaultBg,
      padding: outerPadding,
      child: SizedBox(
        height: innerHeight,
        child: Stack(
          children: [
            if (hasSelection && segments.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: 1 / segments.length,
                  heightFactor: 1,
                  child: slideAnimation != null
                      ? AnimatedBuilder(
                          animation: slideAnimation!,
                          child: capsule,
                          builder: (_, child) {
                            final raw = slideAnimation!.value;
                            final clamped = raw.isFinite
                                ? raw.clamp(0.0, maxIndex.toDouble())
                                : selectedIndex.toDouble();
                            return FractionalTranslation(
                              translation: Offset(clamped, 0),
                              child: child,
                            );
                          },
                        )
                      : clampedSlide != null
                      ? FractionalTranslation(
                          translation: Offset(clampedSlide, 0),
                          child: capsule,
                        )
                      : AnimatedSlide(
                          offset: Offset(selectedIndex.toDouble(), 0),
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: capsule,
                        ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final seg in segments)
                  Expanded(
                    child: _CapsuleSegmentTile<T>(
                      segment: seg,
                      isSelected: seg.value == selected,
                      activeColor: activeColor ?? c.capsuleActiveText,
                      fontSize: fontSize,
                      padding: segmentPadding,
                      enabled: onChanged != null,
                      onTap: onChanged == null
                          ? null
                          : () {
                              if (seg.value != selected) {
                                HapticFeedback.selectionClick();
                              }
                              onChanged!(seg.value);
                            },
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    if (maxWidth == null) return pillContent;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth!),
        child: pillContent,
      ),
    );
  }
}

class _CapsuleSegmentTile<T> extends StatelessWidget {
  const _CapsuleSegmentTile({
    required this.segment,
    required this.isSelected,
    required this.activeColor,
    required this.fontSize,
    required this.padding,
    required this.enabled,
    required this.onTap,
  });

  final CapsuleSegment<T> segment;
  final bool isSelected;
  final Color activeColor;
  final double fontSize;
  final EdgeInsets padding;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = isSelected
        ? (segment.activeColor ?? activeColor)
        : (enabled ? c.textSecondary : c.textMuted);

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          splashFactory: NoSplash.splashFactory,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          onTap: onTap,
          child: Padding(
            padding: padding,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (segment.icon != null) ...[
                      Icon(segment.icon, size: 15, color: fg),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      segment.label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Non-solid borderless Telegram frosted-glass primary action pill (used for
/// sticky Save buttons on Log Trade, Daily Review, and Weekly Review).
class GlassActionPill extends StatelessWidget {
  const GlassActionPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.useBlur = false,
    this.foregroundColor,
    this.backgroundColor,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final bool useBlur;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onPressed != null && !busy;
    final fg = foregroundColor ?? c.accent;
    final bg =
        backgroundColor ??
        (isDark
            ? const Color(0xFF28333F).withValues(alpha: useBlur ? 0.84 : 0.96)
            : c.accentSoft);
    final effectiveFg = enabled ? fg : fg.withValues(alpha: 0.48);
    final effectiveBg = enabled
        ? bg
        : bg.withValues(alpha: (bg.a * (isDark ? 0.55 : 0.65)).clamp(0.0, 1.0));

    return Semantics(
      button: true,
      enabled: enabled,
      child: RepaintBoundary(
        child: BlurPill(
          sigma: 0,
          elevated: true,
          showBorder: !isDark,
          backgroundColor: effectiveBg,
          padding: EdgeInsets.zero,
          onTap: enabled
              ? () {
                  HapticFeedback.lightImpact();
                  onPressed?.call();
                }
              : null,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Center(
              child: busy
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: effectiveFg,
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (icon != null) ...[
                              Icon(icon, size: 19, color: effectiveFg),
                              const SizedBox(width: 7),
                            ],
                            Text(
                              label,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.1,
                                color: effectiveFg,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Capsule-styled [AppBar.bottom] tab switcher synced with [DefaultTabController].
/// Matches [JournalSwitch] (`Trades | Calendar`) across multi-tab screens.
class CapsuleTabBar extends StatefulWidget implements PreferredSizeWidget {
  const CapsuleTabBar({
    super.key,
    required this.tabs,
    this.maxWidth = 300,
  });

  final List<String> tabs;
  final double maxWidth;

  @override
  Size get preferredSize => const Size.fromHeight(48);

  @override
  State<CapsuleTabBar> createState() => _CapsuleTabBarState();
}

class _CapsuleTabBarState extends State<CapsuleTabBar> {
  TabController? _controller;
  Animation<double>? _animation;
  int _selectedIndex = 0;

  void _onAnimationTick() {
    if (widget.tabs.isEmpty) return;
    final maxIdx = widget.tabs.length - 1;
    final value = _animation?.value ?? _controller?.index.toDouble() ?? 0.0;
    final raw = value.isFinite ? value.clamp(0.0, maxIdx.toDouble()) : 0.0;
    final next = raw.round().clamp(0, maxIdx);
    if (next != _selectedIndex && mounted) {
      setState(() => _selectedIndex = next);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = DefaultTabController.maybeOf(context);
    if (next != _controller) {
      _animation?.removeListener(_onAnimationTick);
      _controller = next;
      _animation = next?.animation;
      _animation?.addListener(_onAnimationTick);
      _selectedIndex = (next?.index ?? 0).clamp(
        0,
        widget.tabs.isEmpty ? 0 : widget.tabs.length - 1,
      );
    }
  }

  @override
  void dispose() {
    _animation?.removeListener(_onAnimationTick);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: CompactCapsuleSwitcher<int>(
        maxWidth: widget.maxWidth,
        height: 36,
        elevated: true,
        showBorder: true,
        fontSize: 13,
        slideAnimation: _animation,
        segments: [
          for (var i = 0; i < widget.tabs.length; i++)
            CapsuleSegment(value: i, label: widget.tabs[i]),
        ],
        selected: _selectedIndex.clamp(
          0,
          widget.tabs.isEmpty ? 0 : widget.tabs.length - 1,
        ),
        onChanged: (i) {
          final controller = _controller;
          if (controller != null && i != controller.index) {
            final reduceMotion = MediaQuery.disableAnimationsOf(context);
            controller.animateTo(
              i,
              duration: reduceMotion ? Duration.zero : kTabScrollDuration,
            );
          }
        },
      ),
    );
  }
}
