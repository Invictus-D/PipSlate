import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Clean solid pill surface optimized for Dark, AMOLED, and Light modes.
/// Replaces glass/blur filters for crisp legibility and zero GPU overhead.
class BlurPill extends StatelessWidget {
  const BlurPill({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    this.borderRadius = 999,
    this.sigma = 0,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 0.8,
    this.elevated = false,
    this.showBorder = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double sigma;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final bool elevated;
  final bool showBorder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    final effectiveBorder = showBorder
        ? (borderColor ?? c.border)
        : (borderColor != null && borderColor != c.blurBorder
              ? borderColor
              : (elevated && !isDark ? c.border.withValues(alpha: 0.75) : null));
    final baseColor =
        backgroundColor ?? (elevated ? c.surface : c.surfaceElevated);
    final borderSide = effectiveBorder == null || effectiveBorder.a == 0
        ? BorderSide.none
        : BorderSide(color: effectiveBorder, width: borderWidth);
    final paddedChild = Padding(padding: padding, child: child);

    Widget content;
    if (onTap != null) {
      content = Material(
        color: baseColor,
        shape: RoundedRectangleBorder(borderRadius: radius, side: borderSide),
        clipBehavior: Clip.antiAlias,
        child: InkWell(borderRadius: radius, onTap: onTap, child: paddedChild),
      );
    } else {
      content = DecoratedBox(
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: radius,
          border: borderSide == BorderSide.none
              ? null
              : Border.all(color: borderSide.color, width: borderSide.width),
        ),
        child: paddedChild,
      );
    }

    if (elevated) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.34)
                  : const Color(0xFF0F172A).withValues(alpha: 0.07),
              blurRadius: isDark ? 8 : 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: content,
      );
    }
    if (onTap == null) return content;
    return _TapScale(child: content);
  }
}

/// Passive pointer-driven micro-scale (0.95) for tactile pill press feedback.
/// Placed outside [BackdropFilter] so it stays a pure GPU transform.
class _TapScale extends StatefulWidget {
  const _TapScale({required this.child});

  final Widget child;

  @override
  State<_TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<_TapScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? 0.95 : 1.0,
        duration: reduceMotion
            ? Duration.zero
            : Duration(milliseconds: _pressed ? 90 : 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
