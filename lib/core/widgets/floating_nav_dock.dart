import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import 'blur_pill.dart';

/// The content scrolls behind the pill, but its final row must clear the dock.
double dockInset(BuildContext context) =>
    MediaQuery.viewPaddingOf(context).bottom + 116;

class FloatingNavDock extends StatelessWidget {
  const FloatingNavDock({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    this.blur = true,
  });
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final bool blur;
  static const tabs = [
    ('Overview', Icons.home_outlined, Icons.home_rounded),
    ('Journal', Icons.menu_book_outlined, Icons.book_rounded),
    ('Insights', Icons.analytics_outlined, Icons.analytics_rounded),
  ];
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final labelHeight = MediaQuery.textScalerOf(
      context,
    ).scale(12).clamp(12.0, 24.0);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: FractionallySizedBox(
            widthFactor: .88,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlurPill(
                sigma: blur ? 12 : 0,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SizedBox(
                  height: 56 + labelHeight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, tab) in tabs.indexed)
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: currentIndex == index,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(60),
                                onTap: () => onSelectTab(index),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        currentIndex == index ? tab.$3 : tab.$2,
                                        color: index == currentIndex
                                            ? c.accent
                                            : c.textPrimary,
                                        size: 25,
                                      ),
                                      const SizedBox(height: 3),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          tab.$1,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: index == currentIndex
                                                ? c.accent
                                                : c.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class JournalSwitch extends StatelessWidget implements PreferredSizeWidget {
  const JournalSwitch({super.key, required this.calendar});
  final bool calendar;
  @override
  Size get preferredSize => const Size.fromHeight(60);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: BlurPill(
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          for (final isCalendar in [false, true])
            Expanded(
              child: TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: isCalendar == calendar
                      ? context.colors.accentSoft
                      : null,
                  foregroundColor: isCalendar == calendar
                      ? context.colors.accent
                      : context.colors.textSecondary,
                ),
                onPressed: () {
                  if (calendar != isCalendar) {
                    context.go(isCalendar ? '/calendar' : '/trades');
                  }
                },
                child: FittedBox(
                  child: Text(isCalendar ? 'Calendar' : 'Trades'),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
