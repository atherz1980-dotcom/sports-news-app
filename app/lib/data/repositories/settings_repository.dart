import '../models/app_settings.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';

class SettingsRepository {
  SettingsRepository({
    required this._storageService,
    required this._notificationService,
  });

  final LocalStorageService _storageService;
  final NotificationService _notificationService;

  AppSettings loadSettings() => _storageService.loadSettings();

  Future<void> saveSettings(AppSettings settings) async {
    await _storageService.saveSettings(settings);
  }

  Future<bool> setBreakingAlertsEnabled(bool enabled) async {
    if (enabled) {
      final granted = await _notificationService.requestPermission();
      if (!granted) return false;
      await _notificationService
          .subscribeToTopic(NotificationService.breakingNewsTopic);
    } else {
      await _notificationService
          .unsubscribeFromTopic(NotificationService.breakingNewsTopic);
    }
    return enabled;
  }
}
