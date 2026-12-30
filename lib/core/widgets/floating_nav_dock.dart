import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../features/settings/theme_controller.dart';
import '../theme/app_colors.dart';
import 'blur_pill.dart';
import 'compact_capsule_switcher.dart';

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
    ('Journal', Icons.menu_book_outlined, Icons.menu_book_rounded),
    ('Insights', Icons.analytics_outlined, Icons.analytics_rounded),
  ];
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelHeight = (MediaQuery.textScalerOf(context).scale(10.5) * 1.45)
        .clamp(15.0, 32.0);
    final dockHeight = 34 + labelHeight;
    final clampedIndex = currentIndex.clamp(0, tabs.length - 1);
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
              child: RepaintBoundary(
                child: BlurPill(
                  sigma: 0,
                  elevated: true,
                  showBorder: true,
                  backgroundColor: isDark
                      ? (c.background == Colors.black
                            ? c.surface
                            : const Color(0xFF171A21))
                      : c.surface,
                  borderColor: isDark
                      ? c.border.withValues(alpha: 0.9)
                      : c.border,
                  padding: const EdgeInsets.all(4),
                  child: SizedBox(
                    height: dockHeight,
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: 1 / tabs.length,
                            heightFactor: 1,
                            child: AnimatedSlide(
                              offset: Offset(clampedIndex.toDouble(), 0),
                              duration: reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: c.accentSoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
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
                                      splashFactory: NoSplash.splashFactory,
                                      splashColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      onTap: () {
                                        if (index != clampedIndex) {
                                          HapticFeedback.selectionClick();
                                        }
                                        onSelectTab(index);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            AnimatedScale(
                                              scale:
                                                  clampedIndex == index &&
                                                      !reduceMotion
                                                  ? 1.07
                                                  : 1.0,
                                              duration: reduceMotion
                                                  ? Duration.zero
                                                  : const Duration(
                                                      milliseconds: 180,
                                                    ),
                                              curve: Curves.easeOutCubic,
                                              child: Icon(
                                                clampedIndex == index
                                                    ? tab.$3
                                                    : tab.$2,
                                                color: index == clampedIndex
                                                    ? c.capsuleActiveText
                                                    : c.textPrimary,
                                                size: 20,
                                              ),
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
                                                      ? c.capsuleActiveText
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
      ),
    );
  }
}

class JournalSwitch extends ConsumerWidget implements PreferredSizeWidget {
  const JournalSwitch({super.key, required this.calendar});
  final bool calendar;
  @override
  Size get preferredSize => const Size.fromHeight(48);
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blur = ref.watch(dockBlurProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: CompactCapsuleSwitcher<bool>(
        maxWidth: 260,
        height: 36,
        useBlur: blur,
        elevated: true,
        showBorder: true,
        fontSize: 13,
        segments: const [
          CapsuleSegment(value: false, label: 'Trades'),
          CapsuleSegment(value: true, label: 'Calendar'),
        ],
        selected: calendar,
        onChanged: (isCalendar) {
          if (calendar != isCalendar) {
            context.go(isCalendar ? '/calendar' : '/trades');
          }
        },
      ),
    );
  }
}
