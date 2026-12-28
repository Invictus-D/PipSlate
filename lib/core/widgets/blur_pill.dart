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
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double sigma;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(borderRadius);

    final useBlur =
        sigma > 0 &&
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.highContrastOf(context);
    final body = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? (useBlur ? c.blurFill : c.surfaceElevated),
        borderRadius: radius,
        border: borderColor == null || borderColor == c.blurBorder
            ? null
            : Border.all(color: borderColor!),
      ),
      child: Padding(padding: padding, child: child),
    );
    final content = ClipRRect(
      borderRadius: radius,
      child: useBlur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: body,
            )
          : body,
    );
    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(borderRadius: radius, onTap: onTap, child: content),
    );
  }
}
