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
    required this.capsuleActiveFill,
    required this.capsuleActiveText,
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
  final Color capsuleActiveFill;
  final Color capsuleActiveText;

  /// Option 1: Crisp Dark Fintech Terminal (TradingView / TradeZella vibe).
  static const dark = AppColors(
    background: Color(0xFF0B0D11),
    surface: Color(0xFF14171D),
    surfaceElevated: Color(0xFF1E222B),
    border: Color(0xFF262B35),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFC6CBD3),
    textMuted: Color(0xFF8E95A2),
    profit: Color(0xFF4ADE80),
    profitSoft: Color(0x244ADE80),
    loss: Color(0xFFF87171),
    lossSoft: Color(0x24F87171),
    accent: Color(0xFF299EFF),
    accentSoft: Color(0x24299EFF),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0x24FBBF24),
    blurFill: Color(0xFF14171D),
    blurBorder: Color(0xFF262B35),
    capsuleActiveFill: Color(0xFF242A35),
    capsuleActiveText: Color(0xFF56B4FF),
  );

  /// Option 1b: Pure black AMOLED Dark variant for OLED screens.
  static const amoledDark = AppColors(
    background: Color(0xFF000000),
    surface: Color(0xFF111318),
    surfaceElevated: Color(0xFF1B1E26),
    border: Color(0xFF242832),
    textPrimary: Color(0xFFFAFAFA),
    textSecondary: Color(0xFFC6CBD3),
    textMuted: Color(0xFF8E95A2),
    profit: Color(0xFF4ADE80),
    profitSoft: Color(0x244ADE80),
    loss: Color(0xFFF87171),
    lossSoft: Color(0x24F87171),
    accent: Color(0xFF299EFF),
    accentSoft: Color(0x24299EFF),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0x24FBBF24),
    blurFill: Color(0xFF111318),
    blurBorder: Color(0xFF242832),
    capsuleActiveFill: Color(0xFF212630),
    capsuleActiveText: Color(0xFF56B4FF),
  );

  /// Option 2: Minimalist Light Journal (Notion / Apple Stocks vibe).
  static const light = AppColors(
    background: Color(0xFFF2F4F7),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFE9EEF4),
    border: Color(0xFFD7DFE9),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    profit: Color(0xFF047857),
    profitSoft: Color(0x1A047857),
    loss: Color(0xFFB91C1C),
    lossSoft: Color(0x1AB91C1C),
    accent: Color(0xFF2563EB),
    accentSoft: Color(0x182563EB),
    warning: Color(0xFFB45309),
    warningSoft: Color(0x1AB45309),
    blurFill: Color(0xFFFFFFFF),
    blurBorder: Color(0xFFD7DFE9),
    capsuleActiveFill: Color(0xFFFFFFFF),
    capsuleActiveText: Color(0xFF1D4ED8),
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
    Color? capsuleActiveFill,
    Color? capsuleActiveText,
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
      capsuleActiveFill: capsuleActiveFill ?? this.capsuleActiveFill,
      capsuleActiveText: capsuleActiveText ?? this.capsuleActiveText,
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
      capsuleActiveFill: Color.lerp(
        capsuleActiveFill,
        other.capsuleActiveFill,
        t,
      )!,
      capsuleActiveText: Color.lerp(
        capsuleActiveText,
        other.capsuleActiveText,
        t,
      )!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
