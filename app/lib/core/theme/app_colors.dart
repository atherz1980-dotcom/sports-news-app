import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Dark Mode (Default) — Monochrome Editorial
  static const Color darkBackground = Color(0xFF0A0B0D);
  static const Color darkSurface = Color(0xFF141619);
  static const Color darkSurfaceElevated = Color(0xFF1B1E23);
  static const Color darkSurfaceVariant = Color(0xFF21252B);
  static const Color darkBorder = Color(0xFF272B33);
  static const Color darkTextPrimary = Color(0xFFF4F5F7);
  static const Color darkTextSecondary = Color(0xFF9AA1AC);
  static const Color darkTextMuted = Color(0xFF6B7280);

  // Light Mode — Crisp Newsprint Monochrome
  static const Color lightBackground = Color(0xFFF5F6F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEBEEF2);
  static const Color lightBorder = Color(0xFFE1E4EA);
  static const Color lightTextPrimary = Color(0xFF111318);
  static const Color lightTextSecondary = Color(0xFF565E6B);
  static const Color lightTextMuted = Color(0xFF818996);

  // Subtle Sports Accents (used with restraint)
  static const Color pitchGreenDark = Color(0xFF10B981);
  static const Color pitchGreenLight = Color(0xFF059669);
  static const Color breakingRedDark = Color(0xFFEF4444);
  static const Color breakingRedLight = Color(0xFFDC2626);
}

extension AppSemanticColors on ThemeData {
  bool get isDarkMode => brightness == Brightness.dark;

  Color get cardSurface =>
      isDarkMode ? AppColors.darkSurface : AppColors.lightSurface;

  Color get chipSurface =>
      isDarkMode ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant;

  Color get subtleBorder =>
      isDarkMode ? AppColors.darkBorder : AppColors.lightBorder;

  Color get textSecondaryColor =>
      isDarkMode ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

  Color get textMutedColor =>
      isDarkMode ? AppColors.darkTextMuted : AppColors.lightTextMuted;

  Color get sportsAccent =>
      isDarkMode ? AppColors.pitchGreenDark : AppColors.pitchGreenLight;

  Color get breakingAccent =>
      isDarkMode ? AppColors.breakingRedDark : AppColors.breakingRedLight;
}
