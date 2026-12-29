import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';

import 'glass_rim_painter.dart';

/// Drop-in Telegram-style Liquid Glass backdrop effect powered by
/// `shaders/liquid_glass.frag` on Impeller (with automatic frosted-blur fallback
/// on Skia / software / test renderers).
class LiquidGlassBackdrop extends StatefulWidget {
  const LiquidGlassBackdrop({
    super.key,
    required this.borderRadius,
    required this.blurSigma,
    required this.tintColor,
    required this.child,
    this.thickness = 10.0,
    this.refractIndex = 1.45,
    this.refractIntensity = 0.25,
    this.rimTopColor,
    this.rimBottomColor,
    this.outlineColor = Colors.transparent,
    this.rimStrokeWidth = 0.65,
  });

  final BorderRadius borderRadius;
  final double blurSigma;
  final Color tintColor;
  final Widget child;
  final double thickness;
  final double refractIndex;
  final double refractIntensity;
  final Color? rimTopColor;
  final Color? rimBottomColor;
  final Color outlineColor;
  final double rimStrokeWidth;

  @override
  State<LiquidGlassBackdrop> createState() => _LiquidGlassBackdropState();
}

class _LiquidGlassBackdropState extends State<LiquidGlassBackdrop> {
  static ui.FragmentProgram? _cachedProgram;
  static bool _loadingProgram = false;
  ui.FragmentShader? _shader;

  ui.ImageFilter? _cachedFilter;
  Size? _lastSize;
  double? _lastDpr;
  double? _lastSigma;
  Color? _lastTint;
  BorderRadius? _lastRadius;

  @override
  void initState() {
    super.initState();
    _ensureShaderLoaded();
  }

  @override
  void dispose() {
    _shader?.dispose();
    _shader = null;
    _cachedFilter = null;
    super.dispose();
  }

  Future<void> _ensureShaderLoaded() async {
    if (!ui.ImageFilter.isShaderFilterSupported) return;
    if (_cachedProgram != null) {
      if (mounted) {
        setState(() => _shader = _cachedProgram!.fragmentShader());
      }
      return;
    }
    if (_loadingProgram) return;
    _loadingProgram = true;
    try {
      _cachedProgram = await ui.FragmentProgram.fromAsset(
        'shaders/liquid_glass.frag',
      );
      if (mounted) {
        setState(() {
          _shader = _cachedProgram!.fragmentShader();
          _cachedFilter = null;
        });
      }
    } catch (_) {
      // Fallback gracefully to frosted blur if shader asset isn't available.
    } finally {
      _loadingProgram = false;
    }
  }

  ui.ImageFilter _buildFilter(Size size, double dpr) {
    if (_cachedFilter != null &&
        _lastSize == size &&
        _lastDpr == dpr &&
        _lastSigma == widget.blurSigma &&
        _lastTint == widget.tintColor &&
        _lastRadius == widget.borderRadius) {
      return _cachedFilter!;
    }

    final blur = ui.ImageFilter.blur(
      sigmaX: widget.blurSigma,
      sigmaY: widget.blurSigma,
      tileMode: TileMode.clamp,
    );

    final useShader =
        ui.ImageFilter.isShaderFilterSupported &&
        _shader != null &&
        !size.isEmpty;

    final ui.ImageFilter result;
    if (!useShader) {
      result = blur;
    } else {
      final shader = _shader!;
      final a = widget.tintColor.a;
      final pw = size.width * dpr;
      final ph = size.height * dpr;
      shader.setFloat(0, pw);
      shader.setFloat(1, ph);
      shader.setFloat(2, pw);
      shader.setFloat(3, ph);
      shader.setFloat(4, widget.borderRadius.bottomRight.x * dpr);
      shader.setFloat(5, widget.borderRadius.topRight.x * dpr);
      shader.setFloat(6, widget.borderRadius.bottomLeft.x * dpr);
      shader.setFloat(7, widget.borderRadius.topLeft.x * dpr);
      shader.setFloat(8, widget.thickness * dpr);
      shader.setFloat(9, widget.refractIndex);
      shader.setFloat(10, widget.refractIntensity);
      shader.setFloat(11, widget.tintColor.r * a);
      shader.setFloat(12, widget.tintColor.g * a);
      shader.setFloat(13, widget.tintColor.b * a);
      shader.setFloat(14, a);

      result = ui.ImageFilter.compose(
        outer: ui.ImageFilter.shader(shader),
        inner: blur,
      );
    }

    _cachedFilter = result;
    _lastSize = size;
    _lastDpr = dpr;
    _lastSigma = widget.blurSigma;
    _lastTint = widget.tintColor;
    _lastRadius = widget.borderRadius;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final useShader = ui.ImageFilter.isShaderFilterSupported && _shader != null;
    final topRim =
        widget.rimTopColor ??
        (isDark ? const Color(0x38FFFFFF) : const Color(0xCCFFFFFF));
    final bottomRim =
        widget.rimBottomColor ??
        (isDark ? const Color(0x18FFFFFF) : const Color(0x28000000));

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(
          constraints.maxWidth.isFinite ? constraints.maxWidth : 0,
          constraints.maxHeight.isFinite ? constraints.maxHeight : 0,
        );
        return ClipRRect(
          borderRadius: widget.borderRadius,
          child: BackdropFilter(
            filter: _buildFilter(size, dpr),
            child: CustomPaint(
              foregroundPainter: GlassRimPainter(
                borderRadius: widget.borderRadius,
                topColor: topRim,
                bottomColor: bottomRim,
                outlineColor: widget.outlineColor,
                strokeWidth: widget.rimStrokeWidth,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: useShader ? Colors.transparent : widget.tintColor,
                  borderRadius: widget.borderRadius,
                ),
                child: widget.child,
              ),
            ),
          ),
        );
      },
    );
  }
}
