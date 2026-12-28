import '../models/match_item.dart';
import '../services/local_storage_service.dart';
import '../services/matches_api_service.dart';
import '../services/news_api_service.dart';

class MatchesLoadResult {
  const MatchesLoadResult({
    required this.matches,
    required this.isFromCache,
    this.lastUpdated,
    this.warningMessage,
  });

  final List<MatchItem> matches;
  final bool isFromCache;
  final DateTime? lastUpdated;
  final String? warningMessage;
}

class MatchesRepository {
  MatchesRepository({
    required this._apiService,
    required this._storageService,
  });

  final MatchesApiService _apiService;
  final LocalStorageService _storageService;

  List<MatchItem> getCachedMatches() => _storageService.loadCachedMatches();

  DateTime? getLastUpdated() => _storageService.loadMatchesUpdatedAt();

  Future<MatchesLoadResult> fetchMatches({bool allowCacheFallback = true}) async {
    try {
      final fresh = await _apiService.fetchMatches();
      final now = DateTime.now();
      await _storageService.saveCachedMatches(fresh, updatedAt: now);
      return MatchesLoadResult(
        matches: fresh,
        isFromCache: false,
        lastUpdated: now,
      );
    } on NewsFetchException catch (error) {
      if (allowCacheFallback) {
        final cached = _storageService.loadCachedMatches();
        if (cached.isNotEmpty) {
          return MatchesLoadResult(
            matches: cached,
            isFromCache: true,
            lastUpdated: _storageService.loadMatchesUpdatedAt(),
            warningMessage: error.message,
          );
        }
      }
      rethrow;
    }
  }
}
