import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for the locked `1+2 Combo` design system:
/// - Dark Mode (default): Crisp Dark Fintech Terminal
/// - Light Mode (toggle): Minimalist Light Journal
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.profit,
    required this.profitSoft,
    required this.loss,
    required this.lossSoft,
    required this.accent,
    required this.accentSoft,
    required this.warning,
    required this.warningSoft,
    required this.blurFill,
    required this.blurBorder,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color profit;
  final Color profitSoft;
  final Color loss;
  final Color lossSoft;
  final Color accent;
  final Color accentSoft;
  final Color warning;
  final Color warningSoft;
  final Color blurFill;
  final Color blurBorder;

  /// Option 1: Crisp Dark Fintech Terminal (TradingView / TradeZella vibe).
  static const dark = AppColors(
    background: Color(0xFF000000),
    surface: Color(0xFF101216),
    surfaceElevated: Color(0xFF191E25),
    border: Color(0xFF23262B),
    textPrimary: Color(0xFFFAFAFA),
    textSecondary: Color(0xFFC6CBD3),
    textMuted: Color(0xFF9CA4B1),
    profit: Color(0xFF65EFB2),
    profitSoft: Color(0x2665EFB2),
    loss: Color(0xFFFF8883),
    lossSoft: Color(0x26FF8883),
    accent: Color(0xFF00A4FF),
    accentSoft: Color(0x2600A4FF),
    warning: Color(0xFFF59E0B),
    warningSoft: Color(0x26F59E0B),
    blurFill: Color(0xAD181C24),
    blurBorder: Color(0x28FFFFFF),
  );

  /// Option 2: Minimalist Light Journal (Notion / Apple Stocks vibe).
  static const light = AppColors(
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    profit: Color(0xFF059669),
    profitSoft: Color(0x1F059669),
    loss: Color(0xFFDC2626),
    lossSoft: Color(0x1ADC2626),
    accent: Color(0xFF2563EB),
    accentSoft: Color(0x1A2563EB),
    warning: Color(0xFFD97706),
    warningSoft: Color(0x1FD97706),
    blurFill: Color(0xD6FFFFFF),
    blurBorder: Color(0x1F0F172A),
  );

  Color pnlColor(double value) {
    if (value > 0) return profit;
    if (value < 0) return loss;
    return textSecondary;
  }

  Color pnlSoftColor(double value) {
    if (value > 0) return profitSoft;
    if (value < 0) return lossSoft;
    return surfaceElevated;
  }

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? profit,
    Color? profitSoft,
    Color? loss,
    Color? lossSoft,
    Color? accent,
    Color? accentSoft,
    Color? warning,
    Color? warningSoft,
    Color? blurFill,
    Color? blurBorder,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      profit: profit ?? this.profit,
      profitSoft: profitSoft ?? this.profitSoft,
      loss: loss ?? this.loss,
      lossSoft: lossSoft ?? this.lossSoft,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      blurFill: blurFill ?? this.blurFill,
      blurBorder: blurBorder ?? this.blurBorder,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      profit: Color.lerp(profit, other.profit, t)!,
      profitSoft: Color.lerp(profitSoft, other.profitSoft, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      lossSoft: Color.lerp(lossSoft, other.lossSoft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      blurFill: Color.lerp(blurFill, other.blurFill, t)!,
      blurBorder: Color.lerp(blurBorder, other.blurBorder, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
