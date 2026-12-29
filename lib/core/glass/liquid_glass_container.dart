import 'dart:ui' show ImageFilter;
import 'package:material_ui/material_ui.dart';

import 'glass_rim_painter.dart';

/// Reliable Telegram-style Liquid Glass backdrop for Flutter.
///
/// Uses clamped [ImageFilter.blur] + translucent glass tint + subtle inner
/// vertical specular sheen + smooth directional [GlassRimPainter] rim.
/// Works identically across Impeller (Vulkan/OpenGL ES) and Skia without
/// `uTexSize` UV distortion artifacts behind clipped pills.
class LiquidGlassBackdrop extends StatelessWidget {
  const LiquidGlassBackdrop({
    super.key,
    required this.borderRadius,
    required this.blurSigma,
    required this.tintColor,
    required this.child,
    this.rimTopColor,
    this.rimBottomColor,
    this.outlineColor = Colors.transparent,
    this.rimStrokeWidth = 0.55,
  });

  final BorderRadius borderRadius;
  final double blurSigma;
  final Color tintColor;
  final Widget child;
  final Color? rimTopColor;
  final Color? rimBottomColor;
  final Color outlineColor;
  final double rimStrokeWidth;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topRim =
        rimTopColor ??
        (isDark ? const Color(0x2EFFFFFF) : const Color(0xD9FFFFFF));
    final bottomRim =
        rimBottomColor ??
        (isDark ? const Color(0x14FFFFFF) : const Color(0x22000000));
    final sheenTop = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.white.withValues(alpha: 0.32);
    final sheenBottom = isDark
        ? Colors.black.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.03);

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: blurSigma,
          sigmaY: blurSigma,
          tileMode: TileMode.clamp,
        ),
        child: CustomPaint(
          foregroundPainter: GlassRimPainter(
            borderRadius: borderRadius,
            topColor: topRim,
            bottomColor: bottomRim,
            outlineColor: outlineColor,
            strokeWidth: rimStrokeWidth,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tintColor,
              borderRadius: borderRadius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  sheenTop,
                  Colors.transparent,
                  sheenBottom,
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
