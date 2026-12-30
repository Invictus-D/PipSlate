import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../features/settings/theme_controller.dart';
import 'router.dart';

class TradingJournalApp extends ConsumerWidget {
  const TradingJournalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final accent = ref.watch(accentColorProvider);
    final amoled = ref.watch(amoledDarkProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'PipSlate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(accent),
      darkTheme: AppTheme.dark(accent, amoled),
      themeMode: themeMode,
      themeAnimationDuration: Duration.zero,
      routerConfig: router,
    );
  }
}
