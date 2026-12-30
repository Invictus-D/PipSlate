import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'blur_pill.dart';

/// Liquid-glass pill button without accent check badge (Option 5 clean style).
/// Replaces solid-accent [FilledButton] on Save / Create / Update / New Account
/// actions, with a softer [secondary] variant for Cancel buttons.
class GlassPillButton extends StatelessWidget {
  const GlassPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.height = 48,
    this.padding = const EdgeInsets.symmetric(horizontal: 18),
    this.secondary = false,
  });

  const GlassPillButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.height = 48,
    this.padding = const EdgeInsets.symmetric(horizontal: 18),
  }) : secondary = true;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final double height;
  final EdgeInsetsGeometry padding;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onPressed != null && !isLoading;

    final baseSurface = isDark
        ? (c.background == Colors.black ? c.surface : const Color(0xFF171A21))
        : c.surface;
    final bgColor = secondary ? baseSurface : c.accent;
    final borderColor = secondary
        ? (isDark ? c.border.withValues(alpha: 0.95) : c.border)
        : Colors.white.withValues(alpha: isDark ? 0.28 : 0.35);
    final accentIsDark =
        ThemeData.estimateBrightnessForColor(c.accent) == Brightness.dark;
    final fgColor = secondary
        ? c.textSecondary
        : (accentIsDark ? Colors.white : const Color(0xFF0D1017));

    final effectiveBg = enabled || isLoading
        ? bgColor
        : Color.alphaBlend(
            bgColor.withValues(alpha: 0.45),
            baseSurface,
          );
    final effectiveBorder = enabled || isLoading
        ? borderColor
        : borderColor.withValues(alpha: borderColor.a * 0.45);
    final effectiveFg = enabled || isLoading
        ? fgColor
        : fgColor.withValues(alpha: 0.45);

    return BlurPill(
      elevated: !secondary && (enabled || isLoading),
      showBorder: true,
      backgroundColor: effectiveBg,
      borderColor: effectiveBorder,
      borderWidth: 0.5,
      padding: EdgeInsets.zero,
      onTap: enabled ? onPressed : null,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading) ...[
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: effectiveFg,
                  ),
                ),
                const SizedBox(width: 8),
              ] else if (icon != null) ...[
                Icon(icon, size: 18, color: effectiveFg),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: effectiveFg,
                    fontWeight: secondary ? FontWeight.w600 : FontWeight.w700,
                    fontSize: height <= 40 ? 13.5 : 14.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
