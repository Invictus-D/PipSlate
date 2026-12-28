import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../features/settings/theme_controller.dart';
import '../theme/app_colors.dart';
import 'blur_pill.dart';

/// The content scrolls behind the pill, but its final row must clear the dock.
double dockInset(BuildContext context) =>
    MediaQuery.viewPaddingOf(context).bottom + 78;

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelHeight = MediaQuery.textScalerOf(
      context,
    ).scale(10.5).clamp(10.5, 19.0);
    final dockHeight = 36 + labelHeight;
    final clampedIndex = currentIndex.clamp(0, tabs.length - 1);
    final alignX = tabs.length > 1
        ? -1.0 + (2.0 * clampedIndex / (tabs.length - 1))
        : 0.0;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: LayoutBuilder(
            builder: (context, box) => SizedBox(
              width: (box.maxWidth * .78).clamp(0.0, 320.0),
              child: BlurPill(
                sigma: blur ? 24 : 0,
                elevated: true,
                showBorder: false,
                padding: const EdgeInsets.all(4),
                child: SizedBox(
                  height: dockHeight,
                  child: Stack(
                    children: [
                      AnimatedAlign(
                        alignment: Alignment(alignX, 0),
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: FractionallySizedBox(
                          widthFactor: 1 / tabs.length,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(
                                      0xFF28333F,
                                    ).withValues(alpha: 0.88)
                                  : c.accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (index, tab) in tabs.indexed)
                            Expanded(
                              child: Semantics(
                                button: true,
                                selected: clampedIndex == index,
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(999),
                                    onTap: () => onSelectTab(index),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            clampedIndex == index
                                                ? tab.$3
                                                : tab.$2,
                                            color: index == clampedIndex
                                                ? c.accent
                                                : c.textPrimary,
                                            size: 20,
                                          ),
                                          const SizedBox(height: 1.5),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              tab.$1,
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight:
                                                    index == clampedIndex
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                                color: index == clampedIndex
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

class JournalSwitch extends ConsumerWidget implements PreferredSizeWidget {
  const JournalSwitch({super.key, required this.calendar});
  final bool calendar;
  @override
  Size get preferredSize => const Size.fromHeight(54);
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final blur = ref.watch(dockBlurProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: BlurPill(
        sigma: blur ? 24 : 0,
        elevated: true,
        showBorder: false,
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (final isCalendar in [false, true])
              Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: const StadiumBorder(),
                    backgroundColor: isCalendar == calendar
                        ? (isDark
                              ? const Color(0xFF28333F).withValues(alpha: 0.88)
                              : c.accentSoft)
                        : null,
                    foregroundColor: isCalendar == calendar
                        ? c.accent
                        : c.textSecondary,
                  ),
                  onPressed: () {
                    if (calendar != isCalendar) {
                      context.go(isCalendar ? '/calendar' : '/trades');
                    }
                  },
                  child: FittedBox(
                    child: Text(
                      isCalendar ? 'Calendar' : 'Trades',
                      style: TextStyle(
                        fontWeight: isCalendar == calendar
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
