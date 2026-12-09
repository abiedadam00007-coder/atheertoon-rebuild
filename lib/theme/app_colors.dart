import 'package:flutter/material.dart';

enum AppThemePresetId {
  defaultDark,
  amoledMidnight,
  crimsonNight,
  emeraldAbyss,
}

@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color primary;
  final Color secondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color vipGold;
  final Color success;
  final Color danger;

  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.primary,
    required this.secondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.vipGold,
    required this.success,
    required this.danger,
  });

  static const defaultDark = AppColors(
    background: Color(0xFF0D0F17),
    surface: Color(0xFF151824),
    surfaceElevated: Color(0xFF1E2233),
    primary: Color(0xFF7C5CFF),
    secondary: Color(0xFF38BDF8),
    textPrimary: Color(0xFFF4F6FB),
    textSecondary: Color(0xFF9AA3B8),
    border: Color(0xFF282E42),
    vipGold: Color(0xFFF5B942),
    success: Color(0xFF22C55E),
    danger: Color(0xFFEF4444),
  );

  static const amoledMidnight = AppColors(
    background: Color(0xFF000000),
    surface: Color(0xFF0B0C10),
    surfaceElevated: Color(0xFF161822),
    primary: Color(0xFF8B5CF6),
    secondary: Color(0xFF06B6D4),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF8F96A8),
    border: Color(0xFF1F2230),
    vipGold: Color(0xFFFBBF24),
    success: Color(0xFF10B981),
    danger: Color(0xFFF43F5E),
  );

  static const crimsonNight = AppColors(
    background: Color(0xFF120B0E),
    surface: Color(0xFF1C1116),
    surfaceElevated: Color(0xFF281820),
    primary: Color(0xFFE11D48),
    secondary: Color(0xFFFB7185),
    textPrimary: Color(0xFFFCF2F5),
    textSecondary: Color(0xFFB596A1),
    border: Color(0xFF38222C),
    vipGold: Color(0xFFF5B942),
    success: Color(0xFF22C55E),
    danger: Color(0xFFFF4D4D),
  );

  static const emeraldAbyss = AppColors(
    background: Color(0xFF081210),
    surface: Color(0xFF0F1F1B),
    surfaceElevated: Color(0xFF172E28),
    primary: Color(0xFF10B981),
    secondary: Color(0xFF34D399),
    textPrimary: Color(0xFFECFDF5),
    textSecondary: Color(0xFF8FB3A8),
    border: Color(0xFF213F37),
    vipGold: Color(0xFFF5B942),
    success: Color(0xFF22C55E),
    danger: Color(0xFFEF4444),
  );

  static AppColors fromPreset(AppThemePresetId preset) {
    switch (preset) {
      case AppThemePresetId.defaultDark:
        return defaultDark;
      case AppThemePresetId.amoledMidnight:
        return amoledMidnight;
      case AppThemePresetId.crimsonNight:
        return crimsonNight;
      case AppThemePresetId.emeraldAbyss:
        return emeraldAbyss;
    }
  }

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? primary,
    Color? secondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? vipGold,
    Color? success,
    Color? danger,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      vipGold: vipGold ?? this.vipGold,
      success: success ?? this.success,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      vipGold: Color.lerp(vipGold, other.vipGold, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.defaultDark;
}
