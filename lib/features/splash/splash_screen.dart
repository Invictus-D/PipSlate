import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../core/seed/private_journal.dart';
import '../trades/application/trades_controller.dart';

const kSetupCompleteKey = 'pipslate_setup_complete';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _logoScale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(parent: _introController, curve: Curves.easeOutCubic),
    );
    _logoOpacity = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeOut,
    );

    _runSequence();
  }

  Future<void> _runSequence() async {
    final prefsFuture = SharedPreferences.getInstance();
    // Open the existing local database while the splash animation runs.
    prefsFuture.then((prefs) {
      if (mounted && (prefs.getBool(kSetupCompleteKey) ?? false)) {
        ref.read(allTradesStreamProvider.future).ignore();
      }
    }).ignore();

    await _introController.forward();
    if (!mounted) return;

    bool setupDone = false;
    try {
      final prefs = await prefsFuture;
      setupDone = prefs.getBool(kSetupCompleteKey) ?? false;
    } catch (_) {
      setupDone = false;
    }
    if (!mounted) return;

    if (setupDone || PrivateJournal.enabled) {
      context.go('/home');
    } else {
      context.go('/setup');
    }
  }

  @override
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Scaffold(
      backgroundColor: c.background,
      body: Center(
        child: FadeTransition(
          opacity: _logoOpacity,
          child: ScaleTransition(
            scale: _logoScale,
            child: Container(
              width: 136,
              height: 136,
              padding: isLight ? const EdgeInsets.all(14) : EdgeInsets.zero,
              decoration: isLight
                  ? BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    )
                  : null,
              child: Image.asset(
                'assets/images/pipslate_logo.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
