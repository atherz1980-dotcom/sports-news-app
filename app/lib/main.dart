import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config/feature_flags.dart';
import 'data/repositories/news_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/fcm_notification_service.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/news_api_service.dart';
import 'ui/view_models/news_controller.dart';
import 'ui/view_models/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final storageService = await LocalStorageService.create();
  final notificationService = NotificationServiceFactory.create(
    fcmEnabled: FeatureFlags.enableFcm,
  );
  await notificationService.initialize();

  final apiService = NewsApiService();
  final newsRepository = NewsRepository(
    apiService: apiService,
    storageService: storageService,
  );
  final settingsRepository = SettingsRepository(
    storageService: storageService,
    notificationService: notificationService,
  );

  final settingsController = SettingsController(repository: settingsRepository)
    ..initialize();
  final newsController = NewsController(repository: newsRepository)
    ..initialize();

  runApp(
    NabdSportApp(
      newsController: newsController,
      settingsController: settingsController,
    ),
  );
}
