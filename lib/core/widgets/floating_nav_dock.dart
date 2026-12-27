import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'blur_pill.dart';

/// Floating translucent frosted blur pill dock matching the locked 1+2 Combo
/// design system: Home | Trades | + Quick Log | Calendar | More.
class FloatingNavDock extends StatelessWidget {
  const FloatingNavDock({
    required this.currentIndex,
    required this.onSelectTab,
    required this.onQuickLog,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onQuickLog;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: BlurPill(
              borderRadius: 24,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _NavItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    isActive: currentIndex == 0,
                    onTap: () => onSelectTab(0),
                  ),
                  _NavItem(
                    icon: Icons.candlestick_chart_rounded,
                    label: 'Trades',
                    isActive: currentIndex == 1,
                    onTap: () => onSelectTab(1),
                  ),
                  _QuickLogButton(color: c.accent, onTap: onQuickLog),
                  _NavItem(
                    icon: Icons.calendar_month_rounded,
                    label: 'Calendar',
                    isActive: currentIndex == 2,
                    onTap: () => onSelectTab(2),
                  ),
                  _NavItem(
                    icon: Icons.grid_view_rounded,
                    label: 'More',
                    isActive: currentIndex == 3,
                    onTap: () => onSelectTab(3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tint = isActive ? c.accent : c.textMuted;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isActive,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            // A centered Container otherwise expands to the full Scaffold height.
            height: 56,
            decoration: BoxDecoration(
              color: isActive ? c.accentSoft : null,
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 21, color: tint),
                const SizedBox(height: 3),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isActive ? tint : c.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickLogButton extends StatelessWidget {
  const _QuickLogButton({required this.color, required this.onTap});

  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Log new trade',
      child: Material(
        color: color,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.add_rounded, color: Colors.white, size: 26),
          ),
        ),
      ),
    );
  }
}
