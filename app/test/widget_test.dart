import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nabd_sport/core/constants/app_constants.dart';
import 'package:nabd_sport/core/theme/app_theme.dart';
import 'package:nabd_sport/core/utils/share_helper.dart';
import 'package:nabd_sport/core/utils/time_ago_ar.dart';
import 'package:nabd_sport/data/models/match_item.dart';
import 'package:nabd_sport/data/models/news_article.dart';
import 'package:nabd_sport/data/repositories/matches_repository.dart';
import 'package:nabd_sport/data/repositories/news_repository.dart';
import 'package:nabd_sport/data/repositories/settings_repository.dart';
import 'package:nabd_sport/data/services/fcm_notification_service.dart';
import 'package:nabd_sport/data/services/local_storage_service.dart';
import 'package:nabd_sport/data/services/matches_api_service.dart';
import 'package:nabd_sport/data/services/news_api_service.dart';
import 'package:nabd_sport/data/services/notification_service.dart';
import 'package:nabd_sport/ui/core/widgets/article_image.dart';
import 'package:nabd_sport/ui/features/matches/widgets/match_card.dart';
import 'package:nabd_sport/ui/view_models/matches_controller.dart';
import 'package:nabd_sport/ui/view_models/news_controller.dart';
import 'package:nabd_sport/ui/view_models/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNewsApiService extends NewsApiService {
  _FakeNewsApiService({this.articles = const [], this.shouldThrow = false});

  final List<NewsArticle> articles;
  final bool shouldThrow;

  @override
  Future<List<NewsArticle>> fetchLatestNews() async {
    if (shouldThrow) {
      throw const NewsFetchException(
        'لا يوجد اتصال بالإنترنت.',
        isOffline: true,
      );
    }
    return articles;
  }
}

class _FakeMatchesApiService extends MatchesApiService {
  _FakeMatchesApiService({this.matches = const [], this.shouldThrow = false});

  final List<MatchItem> matches;
  final bool shouldThrow;

  @override
  Future<List<MatchItem>> fetchMatches() async {
    if (shouldThrow) {
      throw const NewsFetchException(
        'لا يوجد اتصال بالإنترنت.',
        isOffline: true,
      );
    }
    return matches;
  }
}

void main() {
  final sampleArticle = NewsArticle(
    id: 'abc123',
    title: 'الهلال يتصدر دوري روشن بفوز مستحق',
    summary: 'سالم الدوسري يقود الهلال في قمة الرياض بعد صافرة النهاية.',
    imageUrl: 'https://example.com/hilal.jpg',
    articleUrl: 'https://example.com/news/abc123',
    sourceName: 'العربية رياضة',
    category: 'دوري سعودي',
    publishedAt: DateTime.utc(2026, 12, 27, 23, 30),
  );

  final liveMatch = MatchItem(
    id: 'm-live',
    league: 'دوري روشن السعودي',
    homeTeam: 'الهلال',
    awayTeam: 'النصر',
    homeScore: 2,
    awayScore: 1,
    homeLogo: '',
    awayLogo: '',
    status: MatchStatus.live,
    kickoffTime: DateTime.now(),
    date: '2026-12-28',
  );

  final upcomingMatch = MatchItem(
    id: 'm-up',
    league: 'الدوري الإنجليزي الممتاز',
    homeTeam: 'Arsenal',
    awayTeam: 'Liverpool',
    homeLogo: '',
    awayLogo: '',
    status: MatchStatus.upcoming,
    kickoffTime: DateTime.now().add(const Duration(hours: 3)),
    date: '2026-12-28',
  );

  test('NewsArticle serializes and deserializes cleanly', () {
    final json = sampleArticle.toJson();
    final restored = NewsArticle.fromJson(json);

    expect(restored.id, sampleArticle.id);
    expect(restored.title, sampleArticle.title);
    expect(restored.sourceName, sampleArticle.sourceName);
    expect(restored.category, sampleArticle.category);
    expect(restored.hasImage, isTrue);
  });

  test('MatchItem serializes and deserializes cleanly', () {
    final json = liveMatch.toJson();
    final restored = MatchItem.fromJson(json);

    expect(restored.id, liveMatch.id);
    expect(restored.league, 'دوري روشن السعودي');
    expect(restored.homeTeam, 'الهلال');
    expect(restored.homeScore, 2);
    expect(restored.awayScore, 1);
    expect(restored.status, MatchStatus.live);
    expect(restored.isLive, isTrue);
  });

  test('formatTimeAgoAr formats Arabic relative durations accurately', () {
    final now = DateTime(2026, 12, 28, 12, 0);
    expect(
      formatTimeAgoAr(now.subtract(const Duration(seconds: 20)), now: now),
      'الآن',
    );
    expect(
      formatTimeAgoAr(now.subtract(const Duration(minutes: 1)), now: now),
      'منذ دقيقة',
    );
    expect(
      formatTimeAgoAr(now.subtract(const Duration(minutes: 5)), now: now),
      'منذ 5 دقائق',
    );
    expect(
      formatTimeAgoAr(now.subtract(const Duration(hours: 2)), now: now),
      'منذ ساعتين',
    );
    expect(
      formatTimeAgoAr(now.subtract(const Duration(days: 1)), now: now),
      'أمس',
    );
  });

  test('detectTextDirection distinguishes Arabic and English headlines', () {
    expect(detectTextDirection('فوز ريال مدريد'), TextDirection.rtl);
    expect(
      detectTextDirection('Arsenal draw with Crystal Palace'),
      TextDirection.ltr,
    );
  });

  test(
    'NewsController caches feed, supports offline fallback, filters by summary/source/category, and toggles bookmarks',
    () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await LocalStorageService.create();
      final onlineRepo = NewsRepository(
        apiService: _FakeNewsApiService(articles: [sampleArticle]),
        storageService: storage,
      );

      final controller = NewsController(repository: onlineRepo);
      await controller.loadInitial();

      expect(controller.status, FeedLoadStatus.loaded);
      expect(controller.allArticles, hasLength(1));
      expect(controller.isFromCache, isFalse);

      final savedNow = await controller.toggleBookmark(sampleArticle);
      expect(savedNow, isTrue);
      expect(controller.isBookmarked(sampleArticle.id), isTrue);

      expect(
        controller.filterArticles(
          disabledSources: const {},
          query: 'سالم الدوسري',
        ),
        hasLength(1),
      );
      expect(
        controller.filterArticles(
          disabledSources: const {'العربية رياضة'},
          category: 'دوري سعودي',
        ),
        isEmpty,
      );

      final offlineRepo = NewsRepository(
        apiService: _FakeNewsApiService(shouldThrow: true),
        storageService: storage,
      );
      final offlineController = NewsController(repository: offlineRepo);
      await offlineController.loadInitial();

      expect(offlineController.status, FeedLoadStatus.loaded);
      expect(offlineController.isFromCache, isTrue);
    },
  );

  test(
    'MatchesController caches matches, filters live/upcoming, and groups by league',
    () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await LocalStorageService.create();
      final onlineRepo = MatchesRepository(
        apiService: _FakeMatchesApiService(matches: [liveMatch, upcomingMatch]),
        storageService: storage,
      );

      final controller = MatchesController(repository: onlineRepo);
      await controller.loadInitial();

      expect(controller.status, MatchesLoadStatus.loaded);
      expect(controller.allMatches, hasLength(2));
      expect(controller.liveCount, 1);
      expect(controller.groupedMatches.keys, hasLength(2));

      controller.setFilter(MatchFilter.live);
      expect(controller.filteredMatches, hasLength(1));
      expect(controller.filteredMatches.first.id, 'm-live');

      final offlineRepo = MatchesRepository(
        apiService: _FakeMatchesApiService(shouldThrow: true),
        storageService: storage,
      );
      final offlineController = MatchesController(repository: offlineRepo);
      await offlineController.loadInitial();

      expect(offlineController.status, MatchesLoadStatus.loaded);
      expect(offlineController.isFromCache, isTrue);
      expect(offlineController.allMatches, hasLength(2));
    },
  );

  test('SettingsController persists defaultCategory and 3 FCM topics', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final notificationService = LocalNotificationService();
    final repo = SettingsRepository(
      storageService: storage,
      notificationService: notificationService,
    );

    final settingsController = SettingsController(repository: repo)
      ..initialize();
    await settingsController.setDefaultCategory('دوري سعودي');
    await settingsController.setBreakingAlertsEnabled(true);
    await settingsController.setSaudiAlertsEnabled(true);
    await settingsController.setEuropeanAlertsEnabled(true);

    expect(
      notificationService.subscribedTopics,
      containsAll([
        AppConstants.topicBreakingNews,
        AppConstants.topicSaudiLeague,
        AppConstants.topicEuropeanLeagues,
      ]),
    );

    final reloaded = SettingsController(repository: repo)..initialize();
    expect(reloaded.settings.defaultCategory, 'دوري سعودي');
    expect(reloaded.settings.breakingAlertsEnabled, isTrue);
    expect(reloaded.settings.saudiAlertsEnabled, isTrue);
    expect(reloaded.settings.europeanAlertsEnabled, isTrue);
  });

  test('ShareHelper formats share text with title, source, and link', () {
    final formatted = ShareHelper.formatArticleShareText(sampleArticle);
    expect(formatted, contains(sampleArticle.title));
    expect(formatted, contains(sampleArticle.sourceName));
    expect(formatted, contains(sampleArticle.articleUrl));
    expect(formatted, contains('نبض الرياضة'));
  });

  test('NotificationServiceFactory falls back safely when FCM flag is off', () {
    final service = NotificationServiceFactory.create(fcmEnabled: false);
    expect(service, isA<LocalNotificationService>());
  });

  testWidgets('SmartArticleFallback renders source name and category icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: Center(
            child: ArticleImage(
              imageUrl: '',
              sourceName: 'الجزيرة رياضة',
              category: 'دوري سعودي',
              width: 108,
              height: 96,
            ),
          ),
        ),
      ),
    );

    expect(find.text('الجزيرة رياضة'), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events_rounded), findsWidgets);
  });

  testWidgets('MatchCard renders live score and team names cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: MatchCard(match: liveMatch),
          ),
        ),
      ),
    );

    expect(find.text('الهلال'), findsOneWidget);
    expect(find.text('النصر'), findsOneWidget);
    expect(find.text('2  -  1'), findsOneWidget);
    expect(find.text('مباشر'), findsOneWidget);
  });
}
