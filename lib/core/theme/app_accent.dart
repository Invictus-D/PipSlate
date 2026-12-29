import 'package:material_ui/material_ui.dart';

/// Supported accent color presets for PipSlate.
/// Default is [lime], matching the PipSlate logo (`#C4FA04`).
enum AppAccent {
  lime(
    key: 'lime',
    label: 'PipSlate Lime',
    dark: Color(0xFFC4FA04),
    light: Color(0xFF3F6200),
    onDark: Color(0xFF0A0F00),
  ),
  emerald(
    key: 'emerald',
    label: 'Emerald Green',
    dark: Color(0xFF00D09C),
    light: Color(0xFF059669),
    onDark: Color(0xFF04130F),
  ),
  blue(
    key: 'blue',
    label: 'Electric Blue',
    dark: Color(0xFF299EFF),
    light: Color(0xFF2563EB),
    onDark: Color(0xFF001324),
  ),
  violet(
    key: 'violet',
    label: 'Royal Violet',
    dark: Color(0xFFA78BFA),
    light: Color(0xFF7C3AED),
    onDark: Color(0xFF120826),
  ),
  gold(
    key: 'gold',
    label: 'Amber Gold',
    dark: Color(0xFFF5B942),
    light: Color(0xFFB45309),
    onDark: Color(0xFF1A1100),
  );

  const AppAccent({
    required this.key,
    required this.label,
    required this.dark,
    required this.light,
    required this.onDark,
  });

  final String key;
  final String label;
  final Color dark;
  final Color light;
  final Color onDark;

  Color colorFor(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  Color onColorFor(Brightness brightness) =>
      brightness == Brightness.dark ? onDark : Colors.white;

  Color softFor(Brightness brightness) =>
      colorFor(brightness).withValues(alpha: brightness == Brightness.dark ? 0.16 : 0.12);

  static AppAccent fromKey(String? key) {
    return AppAccent.values.firstWhere(
      (a) => a.key == key,
      orElse: () => AppAccent.lime,
    );
  }
}
