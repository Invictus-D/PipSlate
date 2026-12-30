import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../trades/application/trades_controller.dart';

const kSetupCompleteKey = 'pipslate_setup_complete';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _curveController;
  late final AnimationController _morphController;
  late final Animation<double> _curveProgress;
  late final Animation<double> _curveOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _brandFade;

  String _statusText = 'Drawing equity curve...';

  @override
  void initState() {
    super.initState();

    _curveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
    _morphController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );

    _curveProgress = CurvedAnimation(
      parent: _curveController,
      curve: Curves.easeOutCubic,
    );
    _curveOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _morphController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      ),
    );
    _logoScale = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(
        parent: _morphController,
        curve: Curves.easeOutBack,
      ),
    );
    _logoOpacity = CurvedAnimation(
      parent: _morphController,
      curve: const Interval(0.15, 0.8, curve: Curves.easeOut),
    );
    _brandFade = CurvedAnimation(
      parent: _morphController,
      curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
    );

    _runSequence();
  }

  Future<void> _runSequence() async {
    final prefsFuture = SharedPreferences.getInstance();
    // Open the existing local database while the same splash animation runs.
    prefsFuture.then((prefs) {
      if (mounted && (prefs.getBool(kSetupCompleteKey) ?? false)) {
        ref.read(allTradesStreamProvider.future).ignore();
      }
    }).ignore();
    await _curveController.forward();
    if (!mounted) return;
    setState(() => _statusText = 'Preparing local vault...');
    await _morphController.forward();
    if (!mounted) return;
    setState(() => _statusText = 'PipSlate Ready');

    bool setupDone = false;
    try {
      final prefs = await prefsFuture;
      setupDone = prefs.getBool(kSetupCompleteKey) ?? false;
    } catch (_) {
      setupDone = false;
    }
    if (!setupDone) {
      await Future<void>.delayed(const Duration(milliseconds: 420));
    }
    if (!mounted) return;

    if (setupDone) {
      context.go('/home');
    } else {
      context.go('/setup');
    }
  }

  @override
  void dispose() {
    _curveController.dispose();
    _morphController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Scaffold(
      backgroundColor: c.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.14),
                  radius: 0.72,
                  colors: [
                    c.accent.withValues(alpha: isLight ? 0.10 : 0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 240,
                            height: 160,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AnimatedBuilder(
                                  animation: Listenable.merge(
                                    [_curveController, _morphController],
                                  ),
                                  builder: (context, _) {
                                    return Opacity(
                                      opacity: _curveOpacity.value,
                                      child: Transform.scale(
                                        scale:
                                            1.0 -
                                            (0.48 * _morphController.value),
                                        child: CustomPaint(
                                          size: const Size(240, 120),
                                          painter: _EquityCurvePainter(
                                            progress: _curveProgress.value,
                                            accent: c.accent,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                AnimatedBuilder(
                                  animation: _morphController,
                                  builder: (context, child) {
                                    return Opacity(
                                      opacity: _logoOpacity.value,
                                      child: Transform.scale(
                                        scale: _logoScale.value,
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Container(
                                    width: 152,
                                    height: 152,
                                    padding: isLight
                                        ? const EdgeInsets.all(14)
                                        : EdgeInsets.zero,
                                    decoration: isLight
                                        ? BoxDecoration(
                                            color: Colors.black,
                                            borderRadius: BorderRadius.circular(
                                              32,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.18,
                                                ),
                                                blurRadius: 32,
                                                offset: const Offset(0, 16),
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
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          FadeTransition(
                            opacity: _brandFade,
                            child: Text(
                              'Measure discipline, not luck.',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: c.textMuted,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(36, 12, 36, 32),
                  child: Column(
                    children: [
                      AnimatedBuilder(
                        animation: Listenable.merge(
                          [_curveController, _morphController],
                        ),
                        builder: (context, _) {
                          final total =
                              (_curveController.value * 0.65) +
                              (_morphController.value * 0.35);
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: total.clamp(0.0, 1.0),
                              minHeight: 3,
                              backgroundColor: c.border,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                c.accent,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _statusText.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EquityCurvePainter extends CustomPainter {
  _EquityCurvePainter({required this.progress, required this.accent});

  final double progress;
  final Color accent;

  static const _points = [
    Offset(10, 95),
    Offset(45, 88),
    Offset(72, 96),
    Offset(104, 66),
    Offset(132, 74),
    Offset(164, 46),
    Offset(192, 52),
    Offset(228, 18),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final fullPath = Path()..moveTo(_points.first.dx, _points.first.dy);
    for (final p in _points.skip(1)) {
      fullPath.lineTo(p.dx, p.dy);
    }

    final metrics = fullPath.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final drawLen = metric.length * progress;
    final partial = metric.extractPath(0, drawLen);

    if (progress > 0.08) {
      final tangentEnd = metric.getTangentForOffset(drawLen);
      if (tangentEnd != null) {
        final areaPath = Path.from(partial)
          ..lineTo(tangentEnd.position.dx, size.height - 6)
          ..lineTo(_points.first.dx, size.height - 6)
          ..close();
        final fillPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accent.withValues(alpha: 0.28),
              accent.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
        canvas.drawPath(areaPath, fillPaint);
      }
    }

    final linePaint = Paint()
      ..color = accent
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(partial, linePaint);

    final tip = metric.getTangentForOffset(drawLen);
    if (tip != null && progress > 0.05) {
      canvas.drawCircle(tip.position, 6, Paint()..color = Colors.white);
      canvas.drawCircle(
        tip.position,
        6,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EquityCurvePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.accent != accent;
  }
}
