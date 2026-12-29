import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_journal/core/theme/app_theme.dart';
import 'package:trading_journal/core/widgets/blur_pill.dart';
import 'package:trading_journal/core/widgets/floating_nav_dock.dart';

void main() {
  for (final size in const [
    Size(320, 568),
    Size(430, 820),
    Size(390, 844),
    Size(360, 800),
    Size(800, 360),
    Size(768, 1024),
  ]) {
    testWidgets(
      'Bottom dock leaves the dashboard visible and tappable at $size',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var taps = 0;
        final selected = <int>[];
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: MediaQuery(
              data: MediaQueryData(
                size: size,
                padding: const EdgeInsets.only(bottom: 24),
                textScaler: TextScaler.linear(size.width == 360 ? 1 : 2),
              ),
              child: Scaffold(
                body: SizedBox.expand(
                  key: const Key('body'),
                  child: Center(
                    child: TextButton(
                      onPressed: () => taps++,
                      child: const Text('Dashboard'),
                    ),
                  ),
                ),
                bottomNavigationBar: FloatingNavDock(
                  currentIndex: 0,
                  onSelectTab: selected.add,
                ),
              ),
            ),
          ),
        );
        final body = tester.getRect(find.byKey(const Key('body')));
        final dock = tester.getRect(find.byType(FloatingNavDock));
        expect(dock.bottom, size.height);
        expect(
          tester.getSize(find.byType(BlurPill)).width,
          closeTo((size.width * .78).clamp(0, 320).toDouble(), .01),
        );
        expect(dock.height, lessThanOrEqualTo(120));
        expect(body.bottom, dock.top);
        expect(find.byIcon(Icons.add_rounded), findsNothing);
        expect(find.byIcon(Icons.home_rounded), findsOneWidget);
        expect(find.byType(BackdropFilter), findsNothing);
        await tester.tap(find.text('Dashboard'));
        for (final label in ['Overview', 'Journal', 'Insights']) {
          await tester.tap(find.text(label));
        }
        await tester.pumpAndSettle();
        expect(taps, 1);
        expect(selected, [0, 1, 2]);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
