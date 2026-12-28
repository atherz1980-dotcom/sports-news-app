import '../models/news_article.dart';
import '../services/local_storage_service.dart';
import '../services/news_api_service.dart';

class NewsLoadResult {
  const NewsLoadResult({
    required this.articles,
    required this.isFromCache,
    this.lastUpdated,
    this.warningMessage,
  });

  final List<NewsArticle> articles;
  final bool isFromCache;
  final DateTime? lastUpdated;
  final String? warningMessage;
}

class NewsRepository {
  NewsRepository({
    required this._apiService,
    required this._storageService,
  });

  final NewsApiService _apiService;
  final LocalStorageService _storageService;

  List<NewsArticle> getCachedArticles() {
    return _storageService.loadCachedArticles();
  }

  DateTime? getLastUpdated() {
    return _storageService.loadCacheUpdatedAt();
  }

  Future<NewsLoadResult> fetchNews({bool allowCacheFallback = true}) async {
    try {
      final fresh = await _apiService.fetchLatestNews();
      final now = DateTime.now();
      await _storageService.saveCachedArticles(fresh, updatedAt: now);
      return NewsLoadResult(
        articles: fresh,
        isFromCache: false,
        lastUpdated: now,
      );
    } on NewsFetchException catch (error) {
      if (allowCacheFallback) {
        final cached = _storageService.loadCachedArticles();
        if (cached.isNotEmpty) {
          return NewsLoadResult(
            articles: cached,
            isFromCache: true,
            lastUpdated: _storageService.loadCacheUpdatedAt(),
            warningMessage: error.message,
          );
        }
      }
      rethrow;
    }
  }

  List<NewsArticle> getBookmarks() {
    return _storageService.loadBookmarks();
  }

  Future<List<NewsArticle>> toggleBookmark(NewsArticle article) async {
    final current = List<NewsArticle>.from(_storageService.loadBookmarks());
    final existingIndex = current.indexWhere((item) => item.id == article.id);
    if (existingIndex >= 0) {
      current.removeAt(existingIndex);
    } else {
      current.insert(0, article);
    }
    await _storageService.saveBookmarks(current);
    return current;
  }

  Future<void> clearCache() => _storageService.clearArticleCache();
}
