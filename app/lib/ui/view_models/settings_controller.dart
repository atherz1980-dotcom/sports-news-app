import 'package:material_ui/material_ui.dart';

import '../../data/models/app_settings.dart';
import '../../data/repositories/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({required this._repository});

  final SettingsRepository _repository;

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  void initialize() {
    _settings = _repository.loadSettings();
    notifyListeners();
  }

  Future<void> toggleThemeMode() async {
    final nextMode =
        _settings.isDarkMode ? ThemeMode.light : ThemeMode.dark;
    _settings = _settings.copyWith(themeMode: nextMode);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_settings.themeMode == mode) return;
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setFontScale(double scale) async {
    _settings = _settings.copyWith(fontScale: scale);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setSourceEnabled(String sourceName, bool enabled) async {
    final updated = Set<String>.from(_settings.disabledSources);
    if (enabled) {
      updated.remove(sourceName);
    } else {
      updated.add(sourceName);
    }
    _settings = _settings.copyWith(disabledSources: updated);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> enableAllSources() async {
    if (_settings.disabledSources.isEmpty) return;
    _settings = _settings.copyWith(disabledSources: const <String>{});
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setBreakingAlertsEnabled(bool enabled) async {
    final applied = await _repository.setBreakingAlertsEnabled(enabled);
    _settings = _settings.copyWith(breakingAlertsEnabled: applied);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setSaudiAlertsEnabled(bool enabled) async {
    final applied = await _repository.setSaudiAlertsEnabled(enabled);
    _settings = _settings.copyWith(saudiAlertsEnabled: applied);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setEuropeanAlertsEnabled(bool enabled) async {
    final applied = await _repository.setEuropeanAlertsEnabled(enabled);
    _settings = _settings.copyWith(europeanAlertsEnabled: applied);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setDefaultCategory(String category) async {
    if (_settings.defaultCategory == category) return;
    _settings = _settings.copyWith(defaultCategory: category);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }
}
