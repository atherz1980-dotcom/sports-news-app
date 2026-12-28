import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static const String fontFamily = 'Cairo';

  static TextStyle _cairo({
    required double size,
    required double weightValue,
    required FontWeight weight,
    required Color color,
    double height = 1.35,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weightValue)],
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      headlineMedium: _cairo(
        size: 24,
        weightValue: 800,
        weight: FontWeight.w800,
        color: primary,
        height: 1.3,
      ),
      headlineSmall: _cairo(
        size: 20,
        weightValue: 800,
        weight: FontWeight.w800,
        color: primary,
        height: 1.35,
      ),
      titleLarge: _cairo(
        size: 18,
        weightValue: 700,
        weight: FontWeight.w700,
        color: primary,
        height: 1.38,
      ),
      titleMedium: _cairo(
        size: 15.5,
        weightValue: 700,
        weight: FontWeight.w700,
        color: primary,
        height: 1.4,
      ),
      titleSmall: _cairo(
        size: 14,
        weightValue: 600,
        weight: FontWeight.w600,
        color: primary,
        height: 1.35,
      ),
      bodyLarge: _cairo(
        size: 15,
        weightValue: 400,
        weight: FontWeight.w400,
        color: primary,
        height: 1.65,
      ),
      bodyMedium: _cairo(
        size: 13.5,
        weightValue: 400,
        weight: FontWeight.w400,
        color: secondary,
        height: 1.55,
      ),
      bodySmall: _cairo(
        size: 12,
        weightValue: 500,
        weight: FontWeight.w500,
        color: secondary,
        height: 1.35,
      ),
      labelLarge: _cairo(
        size: 14,
        weightValue: 700,
        weight: FontWeight.w700,
        color: primary,
        height: 1.2,
      ),
      labelMedium: _cairo(
        size: 12,
        weightValue: 600,
        weight: FontWeight.w600,
        color: secondary,
        height: 1.2,
      ),
      labelSmall: _cairo(
        size: 11,
        weightValue: 600,
        weight: FontWeight.w600,
        color: secondary,
        height: 1.2,
      ),
    );
  }

  static ThemeData get dark {
    final textTheme = _buildTextTheme(
      AppColors.darkTextPrimary,
      AppColors.darkTextSecondary,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.pitchGreenDark,
        onPrimary: Color(0xFF042117),
        secondary: AppColors.darkTextPrimary,
        onSecondary: AppColors.darkBackground,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkTextPrimary,
        error: AppColors.breakingRedDark,
        outline: AppColors.darkBorder,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
        iconTheme: const IconThemeData(color: AppColors.darkTextPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkSurfaceElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.darkTextPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.pitchGreenDark.withValues(alpha: 0.16),
        height: 68,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return _cairo(
            size: 11.5,
            weightValue: isSelected ? 700 : 500,
            weight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? AppColors.darkTextPrimary
                : AppColors.darkTextMuted,
            height: 1.2,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: isSelected
                ? AppColors.pitchGreenDark
                : AppColors.darkTextMuted,
          );
        }),
      ),
    );
  }

  static ThemeData get light {
    final textTheme = _buildTextTheme(
      AppColors.lightTextPrimary,
      AppColors.lightTextSecondary,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: AppColors.pitchGreenLight,
        onPrimary: Colors.white,
        secondary: AppColors.lightTextPrimary,
        onSecondary: Colors.white,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightTextPrimary,
        error: AppColors.breakingRedLight,
        outline: AppColors.lightBorder,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
        iconTheme: const IconThemeData(color: AppColors.lightTextPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBorder,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.lightTextPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.pitchGreenLight.withValues(alpha: 0.14),
        height: 68,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return _cairo(
            size: 11.5,
            weightValue: isSelected ? 700 : 500,
            weight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? AppColors.lightTextPrimary
                : AppColors.lightTextMuted,
            height: 1.2,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: isSelected
                ? AppColors.pitchGreenLight
                : AppColors.lightTextMuted,
          );
        }),
      ),
    );
  }
}
