import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.fontScale = AppConstants.fontScaleNormal,
    this.disabledSources = const <String>{},
    this.breakingAlertsEnabled = false,
  });

  final ThemeMode themeMode;
  final double fontScale;
  final Set<String> disabledSources;
  final bool breakingAlertsEnabled;

  bool get isDarkMode => themeMode == ThemeMode.dark;

  bool isSourceEnabled(String sourceName) =>
      !disabledSources.contains(sourceName);

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? fontScale,
    Set<String>? disabledSources,
    bool? breakingAlertsEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      fontScale: fontScale ?? this.fontScale,
      disabledSources: disabledSources ?? this.disabledSources,
      breakingAlertsEnabled:
          breakingAlertsEnabled ?? this.breakingAlertsEnabled,
    );
  }
}
