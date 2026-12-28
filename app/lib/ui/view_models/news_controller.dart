import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/news_article.dart';
import '../../data/repositories/news_repository.dart';
import '../../data/services/news_api_service.dart';

enum FeedLoadStatus { initial, loading, loaded, error }

class NewsController extends ChangeNotifier {
  NewsController({required this._repository});

  final NewsRepository _repository;

  FeedLoadStatus _status = FeedLoadStatus.initial;
  FeedLoadStatus get status => _status;

  List<NewsArticle> _allArticles = const [];
  List<NewsArticle> get allArticles => _allArticles;

  List<NewsArticle> _bookmarks = const [];
  List<NewsArticle> get bookmarks => _bookmarks;

  Set<String> get _bookmarkIds => _bookmarks.map((e) => e.id).toSet();

  bool _isRefreshing = false;
  bool get isRefreshing => _isRefreshing;

  bool _isFromCache = false;
  bool get isFromCache => _isFromCache;

  DateTime? _lastUpdated;
  DateTime? get lastUpdated => _lastUpdated;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isOfflineError = false;
  bool get isOfflineError => _isOfflineError;

  String? _warningMessage;
  String? get warningMessage => _warningMessage;

  void initialize() {
    _bookmarks = _repository.getBookmarks();
    final cached = _repository.getCachedArticles();
    if (cached.isNotEmpty) {
      _allArticles = cached;
      _lastUpdated = _repository.getLastUpdated();
      _isFromCache = true;
      _status = FeedLoadStatus.loaded;
      notifyListeners();
      refresh(silent: true);
      return;
    }
    loadInitial();
  }

  Future<void> loadInitial() async {
    _status = FeedLoadStatus.loading;
    _errorMessage = null;
    _warningMessage = null;
    _isOfflineError = false;
    notifyListeners();

    try {
      final result = await _repository.fetchNews(allowCacheFallback: true);
      _allArticles = result.articles;
      _isFromCache = result.isFromCache;
      _lastUpdated = result.lastUpdated;
      _warningMessage = result.warningMessage;
      _status = FeedLoadStatus.loaded;
    } on NewsFetchException catch (error) {
      _errorMessage = error.message;
      _isOfflineError = error.isOffline;
      _status = FeedLoadStatus.error;
    } catch (_) {
      _errorMessage = 'حدث خطأ غير متوقع أثناء تحميل الأخبار.';
      _isOfflineError = false;
      _status = FeedLoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> refresh({bool silent = false}) async {
    if (_isRefreshing) return;
    _isRefreshing = !silent;
    if (!silent) notifyListeners();

    try {
      final result = await _repository.fetchNews(allowCacheFallback: true);
      _allArticles = result.articles;
      _isFromCache = result.isFromCache;
      _lastUpdated = result.lastUpdated;
      _warningMessage = result.warningMessage;
      _errorMessage = null;
      _isOfflineError = false;
      _status = FeedLoadStatus.loaded;
    } on NewsFetchException catch (error) {
      if (_allArticles.isEmpty) {
        _errorMessage = error.message;
        _isOfflineError = error.isOffline;
        _status = FeedLoadStatus.error;
      } else {
        _isFromCache = true;
        _warningMessage = error.message;
      }
    } catch (_) {
      if (_allArticles.isEmpty) {
        _errorMessage = 'حدث خطأ غير متوقع أثناء تحديث الأخبار.';
        _status = FeedLoadStatus.error;
      } else {
        _warningMessage = 'تعذر التحديث الآن. يتم عرض النسخة المحفوظة.';
      }
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  DateTime? get latestFeedTimestamp {
    if (_lastUpdated != null) return _lastUpdated;
    if (_allArticles.isNotEmpty) return _allArticles.first.publishedAt;
    return null;
  }

  List<NewsArticle> visibleArticles(
    Set<String> disabledSources, {
    String category = AppConstants.categoryAll,
  }) {
    return _allArticles.where((article) {
      if (disabledSources.contains(article.sourceName)) return false;
      if (category != AppConstants.categoryAll && article.category != category) {
        return false;
      }
      return true;
    }).toList();
  }

  List<NewsArticle> breakingArticles(
    Set<String> disabledSources, {
    String category = AppConstants.categoryAll,
  }) {
    final visible = visibleArticles(disabledSources, category: category);
    final withImages = visible.where((a) => a.hasImage).toList();
    final source = withImages.length >= AppConstants.breakingNewsCount
        ? withImages
        : visible;
    return source.take(AppConstants.breakingNewsCount).toList();
  }

  List<NewsArticle> feedArticles(
    Set<String> disabledSources, {
    String category = AppConstants.categoryAll,
  }) {
    final visible = visibleArticles(disabledSources, category: category);
    final breakingIds = breakingArticles(
      disabledSources,
      category: category,
    ).map((e) => e.id).toSet();
    final remaining =
        visible.where((article) => !breakingIds.contains(article.id)).toList();
    return remaining.isNotEmpty ? remaining : visible;
  }

  List<String> availableSources() {
    final set = <String>{...AppConstants.defaultKnownSources};
    for (final article in _allArticles) {
      if (article.sourceName.isNotEmpty) set.add(article.sourceName);
    }
    return set.toList();
  }

  List<NewsArticle> filterArticles({
    required Set<String> disabledSources,
    String category = AppConstants.categoryAll,
    String? sourceName,
    String query = '',
  }) {
    final trimmedQuery = query.trim().toLowerCase();
    return visibleArticles(disabledSources, category: category).where((article) {
      if (sourceName != null &&
          sourceName.isNotEmpty &&
          article.sourceName != sourceName) {
        return false;
      }
      if (trimmedQuery.isNotEmpty) {
        final matchesTitle = article.title.toLowerCase().contains(trimmedQuery);
        final matchesSummary =
            article.summary.toLowerCase().contains(trimmedQuery);
        final matchesSource =
            article.sourceName.toLowerCase().contains(trimmedQuery);
        final matchesCategory =
            article.category.toLowerCase().contains(trimmedQuery);
        if (!matchesTitle &&
            !matchesSummary &&
            !matchesSource &&
            !matchesCategory) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  bool isBookmarked(String articleId) => _bookmarkIds.contains(articleId);

  Future<bool> toggleBookmark(NewsArticle article) async {
    final wasSaved = isBookmarked(article.id);
    _bookmarks = await _repository.toggleBookmark(article);
    notifyListeners();
    return !wasSaved;
  }

  Future<void> clearCache() async {
    await _repository.clearCache();
    _isFromCache = false;
    _lastUpdated = null;
    notifyListeners();
  }
}
