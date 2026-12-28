import '../../core/constants/app_constants.dart';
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

  Future<bool> setTopicEnabled(String topic, bool enabled) async {
    if (enabled) {
      final granted = await _notificationService.requestPermission();
      if (!granted) return false;
      await _notificationService.subscribeToTopic(topic);
    } else {
      await _notificationService.unsubscribeFromTopic(topic);
    }
    return enabled;
  }

  Future<bool> setBreakingAlertsEnabled(bool enabled) =>
      setTopicEnabled(AppConstants.topicBreakingNews, enabled);

  Future<bool> setSaudiAlertsEnabled(bool enabled) =>
      setTopicEnabled(AppConstants.topicSaudiLeague, enabled);

  Future<bool> setEuropeanAlertsEnabled(bool enabled) =>
      setTopicEnabled(AppConstants.topicEuropeanLeagues, enabled);
}
