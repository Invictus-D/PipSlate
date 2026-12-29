import 'dart:ui' show ImageFilter;
import 'package:material_ui/material_ui.dart';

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
        backgroundColor ?? (useBlur ? c.blurFill : c.surfaceElevated);
    final hasBorder = effectiveBorder != null && effectiveBorder.a > 0;

    final body = DecoratedBox(
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: radius,
        gradient: useBlur
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        Colors.white.withValues(alpha: 0.11),
                        Colors.white.withValues(alpha: 0.02),
                        Colors.white.withValues(alpha: 0.06),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.42),
                        Colors.white.withValues(alpha: 0.08),
                        Colors.white.withValues(alpha: 0.22),
                      ],
                stops: const [0.0, 0.48, 1.0],
              )
            : null,
        border: !useBlur && hasBorder
            ? Border.all(color: effectiveBorder, width: 0.9)
            : null,
      ),
      child: Padding(padding: padding, child: child),
    );

    Widget glassBody = useBlur
        ? BackdropFilter(
            filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: body,
          )
        : body;

    if (useBlur && hasBorder) {
      glassBody = CustomPaint(
        foregroundPainter: _LiquidGlassBorderPainter(
          radius: borderRadius,
          baseColor: effectiveBorder,
          isDark: isDark,
        ),
        child: glassBody,
      );
    }

    Widget content = ClipRRect(
      borderRadius: radius,
      child: glassBody,
    );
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
                  ? Colors.black.withValues(alpha: 0.42)
                  : const Color(0xFF0F172A).withValues(alpha: 0.11),
              blurRadius: isDark ? 20 : 18,
              offset: const Offset(0, 8),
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

class _LiquidGlassBorderPainter extends CustomPainter {
  const _LiquidGlassBorderPainter({
    required this.radius,
    required this.baseColor,
    required this.isDark,
  });

  final double radius;
  final Color baseColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.5),
      Radius.circular(radius),
    );
    final colors = isDark
        ? [
            Colors.white.withValues(alpha: 0.34),
            baseColor.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.22),
          ]
        : [
            Colors.white.withValues(alpha: 0.90),
            baseColor.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0.72),
          ];
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_LiquidGlassBorderPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.baseColor != baseColor ||
      oldDelegate.isDark != isDark;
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
