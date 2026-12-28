import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_accent.dart';
import '../../../core/theme/app_colors.dart';

/// Reusable Accent Color Chooser used in both Setup Wizard Step 4
/// and the dedicated Appearance settings screen.
class AccentSwatchRow extends StatelessWidget {
  const AccentSwatchRow({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final AppAccent selected;
  final ValueChanged<AppAccent> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final brightness = Theme.of(context).brightness;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Accent Color',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                selected.label,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: c.accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: AppAccent.values.map((preset) {
            final isActive = preset == selected;
            final swatchColor = preset.colorFor(brightness);
            return GestureDetector(
              onTap: () => onChanged(preset),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: isActive ? 36 : 32,
                height: isActive ? 36 : 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: swatchColor,
                  border: Border.all(
                    color: isActive ? c.textPrimary : Colors.transparent,
                    width: isActive ? 2.5 : 0,
                  ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: swatchColor.withValues(alpha: 0.35),
                            blurRadius: 12,
                          ),
                        ]
                      : null,
                ),
                child: isActive
                    ? Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: preset.onColorFor(brightness),
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
