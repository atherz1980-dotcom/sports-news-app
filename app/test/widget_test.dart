import 'dart:ui' show TextDirection;

import 'package:flutter_test/flutter_test.dart';
import 'package:nabd_sport/core/utils/time_ago_ar.dart';
import 'package:nabd_sport/data/models/news_article.dart';
import 'package:nabd_sport/data/repositories/news_repository.dart';
import 'package:nabd_sport/data/services/local_storage_service.dart';
import 'package:nabd_sport/data/services/news_api_service.dart';
import 'package:nabd_sport/ui/view_models/news_controller.dart';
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

void main() {
  final sampleArticle = NewsArticle(
    id: 'abc123',
    title: 'الهلال يتصدر دوري روشن بفوز مستحق',
    summary: 'ملخص المباراة وأبرز الأهداف والتصريحات بعد صافرة النهاية.',
    imageUrl: 'https://example.com/hilal.jpg',
    articleUrl: 'https://example.com/news/abc123',
    sourceName: 'العربية رياضة',
    category: 'دوري سعودي',
    publishedAt: DateTime.utc(2026, 12, 27, 23, 30),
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

  test('formatTimeAgoAr formats Arabic relative durations accurately', () {
    final now = DateTime(2026, 12, 28, 12, 0);
    expect(formatTimeAgoAr(now.subtract(const Duration(seconds: 20)), now: now), 'الآن');
    expect(formatTimeAgoAr(now.subtract(const Duration(minutes: 1)), now: now), 'منذ دقيقة');
    expect(formatTimeAgoAr(now.subtract(const Duration(minutes: 5)), now: now), 'منذ 5 دقائق');
    expect(formatTimeAgoAr(now.subtract(const Duration(minutes: 25)), now: now), 'منذ 25 دقيقة');
    expect(formatTimeAgoAr(now.subtract(const Duration(hours: 2)), now: now), 'منذ ساعتين');
    expect(formatTimeAgoAr(now.subtract(const Duration(days: 1)), now: now), 'أمس');
  });

  test('detectTextDirection distinguishes Arabic and English headlines', () {
    expect(detectTextDirection('فوز ريال مدريد'), TextDirection.rtl);
    expect(detectTextDirection('Arsenal draw with Crystal Palace'), TextDirection.ltr);
  });

  test('NewsController caches feed, supports offline fallback, filters, and toggles bookmarks', () async {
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
    expect(controller.bookmarks, hasLength(1));

    final filteredSaudi = controller.filterArticles(
      disabledSources: const {},
      category: 'دوري سعودي',
    );
    expect(filteredSaudi, hasLength(1));

    final filteredHidden = controller.filterArticles(
      disabledSources: const {'العربية رياضة'},
      category: 'دوري سعودي',
    );
    expect(filteredHidden, isEmpty);

    final offlineRepo = NewsRepository(
      apiService: _FakeNewsApiService(shouldThrow: true),
      storageService: storage,
    );
    final offlineController = NewsController(repository: offlineRepo);
    await offlineController.loadInitial();

    expect(offlineController.status, FeedLoadStatus.loaded);
    expect(offlineController.isFromCache, isTrue);
    expect(offlineController.allArticles, hasLength(1));
  });
}
