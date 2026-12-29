import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Paints Telegram-style directional specular glass rim highlights and outer outline.
class GlassRimPainter extends CustomPainter {
  const GlassRimPainter({
    required this.borderRadius,
    required this.topColor,
    required this.bottomColor,
    required this.outlineColor,
    this.strokeWidth = 0.65,
    this.lightAngleDeg = 0.0,
  });

  final BorderRadius borderRadius;
  final Color topColor;
  final Color bottomColor;
  final Color outlineColor;
  final double strokeWidth;
  final double lightAngleDeg;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final rect = Offset.zero & size;
    final halfStroke = strokeWidth / 2;
    final innerRect = rect.deflate(halfStroke);
    final rrect = borderRadius.toRRect(innerRect);

    final rad = lightAngleDeg * math.pi / 180.0;
    final dx = -math.sin(rad);
    final dy = -math.cos(rad);

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment(dx, dy),
        end: Alignment(-dx, -dy),
        colors: [topColor, Colors.transparent, bottomColor],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);

    if (outlineColor.a > 0) {
      final outlinePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = outlineColor;
      canvas.drawRRect(borderRadius.toRRect(rect.deflate(0.25)), outlinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant GlassRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.topColor != topColor ||
        oldDelegate.bottomColor != bottomColor ||
        oldDelegate.outlineColor != outlineColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.lightAngleDeg != lightAngleDeg;
  }
}
