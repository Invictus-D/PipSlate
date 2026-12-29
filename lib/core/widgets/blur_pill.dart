import 'package:material_ui/material_ui.dart';

import '../glass/liquid_glass_container.dart';
import '../theme/app_colors.dart';

/// Performance-conscious frosted glass pill used selectively (max 2-4 active
/// per screen) for floating navigation docks, account switchers, sticky filter
/// chips, chart tooltips, screenshot overlays, and floating alerts.
class BlurPill extends StatelessWidget {
  const BlurPill({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    this.borderRadius = 999,
    this.sigma = 0,
    this.backgroundColor,
    this.borderColor,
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
  final bool elevated;
  final bool showBorder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    final useBlur =
        sigma > 0 &&
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.highContrastOf(context);
    final effectiveBorder = showBorder
        ? (borderColor ?? (useBlur ? c.blurBorder : c.border))
        : (borderColor != null && borderColor != c.blurBorder
              ? borderColor
              : null);
    final baseColor =
        backgroundColor ??
        (useBlur
            ? (isDark ? const Color(0x38181B22) : const Color(0x8CFFFFFF))
            : c.surfaceElevated);
    final body = DecoratedBox(
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: radius,
        border: effectiveBorder == null || effectiveBorder.a == 0
            ? null
            : Border.all(color: effectiveBorder, width: 0.9),
      ),
      child: Padding(padding: padding, child: child),
    );
    Widget content = useBlur
        ? LiquidGlassBackdrop(
            borderRadius: radius,
            blurSigma: sigma,
            tintColor: baseColor,
            outlineColor: effectiveBorder ?? Colors.transparent,
            child: Padding(padding: padding, child: child),
          )
        : ClipRRect(borderRadius: radius, child: body);
    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(borderRadius: radius, onTap: onTap, child: content),
      );
    }
    if (elevated) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.35)
                  : const Color(0xFF0F172A).withValues(alpha: 0.09),
              blurRadius: isDark ? 18 : 16,
              offset: const Offset(0, 6),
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
