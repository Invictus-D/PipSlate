import 'dart:ui';

import 'package:flutter/material.dart';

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
    this.sigma = 14,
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

    final content = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor ?? c.blurFill,
            borderRadius: radius,
            border: Border.all(color: borderColor ?? c.blurBorder, width: 1),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(borderRadius: radius, onTap: onTap, child: content),
    );
  }
}
