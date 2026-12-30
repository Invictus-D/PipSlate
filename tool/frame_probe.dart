// CI-only entry point. The distributed APK uses lib/main.dart.
import 'package:flutter/widgets.dart';
import 'package:trading_journal/main.dart' as app;

void main() {
  app.main();
  WidgetsBinding.instance.addTimingsCallback((frames) {
    for (final frame in frames) {
      // ignore: avoid_print
      print('PipFrame ${frame.buildDuration.inMicroseconds} '
          '${frame.rasterDuration.inMicroseconds} ${frame.totalSpan.inMicroseconds}');
    }
  });
}
