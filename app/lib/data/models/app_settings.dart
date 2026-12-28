import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.fontScale = AppConstants.fontScaleNormal,
    this.disabledSources = const <String>{},
    this.breakingAlertsEnabled = false,
    this.saudiAlertsEnabled = false,
    this.europeanAlertsEnabled = false,
    this.defaultCategory = AppConstants.categoryAll,
  });

  final ThemeMode themeMode;
  final double fontScale;
  final Set<String> disabledSources;
  final bool breakingAlertsEnabled;
  final bool saudiAlertsEnabled;
  final bool europeanAlertsEnabled;
  final String defaultCategory;

  bool get isDarkMode => themeMode == ThemeMode.dark;

  bool isSourceEnabled(String sourceName) =>
      !disabledSources.contains(sourceName);

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? fontScale,
    Set<String>? disabledSources,
    bool? breakingAlertsEnabled,
    bool? saudiAlertsEnabled,
    bool? europeanAlertsEnabled,
    String? defaultCategory,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      fontScale: fontScale ?? this.fontScale,
      disabledSources: disabledSources ?? this.disabledSources,
      breakingAlertsEnabled:
          breakingAlertsEnabled ?? this.breakingAlertsEnabled,
      saudiAlertsEnabled: saudiAlertsEnabled ?? this.saudiAlertsEnabled,
      europeanAlertsEnabled:
          europeanAlertsEnabled ?? this.europeanAlertsEnabled,
      defaultCategory: defaultCategory ?? this.defaultCategory,
    );
  }
}
