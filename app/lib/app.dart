import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'ui/features/splash/splash_screen.dart';
import 'ui/view_models/matches_controller.dart';
import 'ui/view_models/news_controller.dart';
import 'ui/view_models/settings_controller.dart';

class NabdSportApp extends StatelessWidget {
  const NabdSportApp({
    super.key,
    required this.newsController,
    required this.matchesController,
    required this.settingsController,
  });

  final NewsController newsController;
  final MatchesController matchesController;
  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsController,
      builder: (context, _) {
        final settings = settingsController.settings;

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(settings.fontScale),
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: SplashScreen(
            newsController: newsController,
            matchesController: matchesController,
            settingsController: settingsController,
          ),
        );
      },
    );
  }
}
