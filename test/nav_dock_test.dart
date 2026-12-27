import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_journal/core/theme/app_theme.dart';
import 'package:trading_journal/core/widgets/floating_nav_dock.dart';

void main() {
  for (final size in const [
    Size(320, 568),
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
                  onQuickLog: () => taps++,
                ),
              ),
            ),
          ),
        );
        final body = tester.getRect(find.byKey(const Key('body')));
        final dock = tester.getRect(find.byType(FloatingNavDock));
        expect(dock.bottom, size.height);
        expect(dock.height, lessThanOrEqualTo(100));
        expect(body.bottom, dock.top);
        expect(
          tester.getCenter(find.byIcon(Icons.add_rounded)).dy,
          greaterThan(size.height - 80),
        );
        await tester.tap(find.text('Dashboard'));
        await tester.tap(find.byIcon(Icons.add_rounded));
        for (final label in ['Home', 'Trades', 'Calendar', 'More']) {
          await tester.tap(find.text(label));
        }
        await tester.pumpAndSettle();
        expect(taps, 2);
        expect(selected, [0, 1, 2, 3]);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
