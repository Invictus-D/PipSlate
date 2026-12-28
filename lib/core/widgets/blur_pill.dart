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
    this.showBorder = true,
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
        : null;
    final baseColor =
        backgroundColor ?? (useBlur ? c.blurFill : c.surfaceElevated);
    final gradient = useBlur && backgroundColor == null
        ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    Color.alphaBlend(
                      Colors.white.withValues(alpha: 0.08),
                      baseColor,
                    ),
                    Color.alphaBlend(
                      Colors.black.withValues(alpha: 0.14),
                      baseColor,
                    ),
                  ]
                : [
                    Color.alphaBlend(
                      Colors.white.withValues(alpha: 0.55),
                      baseColor,
                    ),
                    Color.alphaBlend(
                      const Color(0xFFF1F5F9).withValues(alpha: 0.35),
                      baseColor,
                    ),
                  ],
          )
        : null;
    final body = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? baseColor : null,
        gradient: gradient,
        borderRadius: radius,
        border: effectiveBorder == null || effectiveBorder.a == 0
            ? null
            : Border.all(color: effectiveBorder, width: 0.9),
      ),
      child: Padding(padding: padding, child: child),
    );
    Widget content = ClipRRect(
      borderRadius: radius,
      child: useBlur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: body,
            )
          : body,
    );
    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(borderRadius: radius, onTap: onTap, child: content),
      );
    }
    if (!elevated) return content;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.42)
                : const Color(0xFF0F172A).withValues(alpha: 0.10),
            blurRadius: isDark ? 22 : 18,
            spreadRadius: -2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: content,
    );
  }
}
