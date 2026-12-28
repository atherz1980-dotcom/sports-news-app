import 'package:material_ui/material_ui.dart';

import '../../data/models/match_item.dart';
import '../../data/repositories/matches_repository.dart';
import '../../data/services/news_api_service.dart';

enum MatchesLoadStatus { initial, loading, loaded, error }

enum MatchFilter { all, today, live, finished }

class MatchesController extends ChangeNotifier {
  MatchesController({required this._repository});

  final MatchesRepository _repository;

  MatchesLoadStatus _status = MatchesLoadStatus.initial;
  MatchesLoadStatus get status => _status;

  List<MatchItem> _allMatches = const [];
  List<MatchItem> get allMatches => _allMatches;

  MatchFilter _filter = MatchFilter.all;
  MatchFilter get filter => _filter;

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
    final cached = _repository.getCachedMatches();
    if (cached.isNotEmpty) {
      _allMatches = cached;
      _lastUpdated = _repository.getLastUpdated();
      _isFromCache = true;
      _status = MatchesLoadStatus.loaded;
      notifyListeners();
      refresh(silent: true);
      return;
    }
    loadInitial();
  }

  Future<void> loadInitial() async {
    _status = MatchesLoadStatus.loading;
    _errorMessage = null;
    _warningMessage = null;
    _isOfflineError = false;
    notifyListeners();

    try {
      final result = await _repository.fetchMatches(allowCacheFallback: true);
      _allMatches = result.matches;
      _isFromCache = result.isFromCache;
      _lastUpdated = result.lastUpdated;
      _warningMessage = result.warningMessage;
      _status = MatchesLoadStatus.loaded;
    } on NewsFetchException catch (error) {
      _errorMessage = error.message;
      _isOfflineError = error.isOffline;
      _status = MatchesLoadStatus.error;
    } catch (_) {
      _errorMessage = 'حدث خطأ غير متوقع أثناء تحميل المباريات.';
      _isOfflineError = false;
      _status = MatchesLoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> refresh({bool silent = false}) async {
    if (_isRefreshing) return;
    _isRefreshing = !silent;
    if (!silent) notifyListeners();

    try {
      final result = await _repository.fetchMatches(allowCacheFallback: true);
      _allMatches = result.matches;
      _isFromCache = result.isFromCache;
      _lastUpdated = result.lastUpdated;
      _warningMessage = result.warningMessage;
      _errorMessage = null;
      _isOfflineError = false;
      _status = MatchesLoadStatus.loaded;
    } on NewsFetchException catch (error) {
      if (_allMatches.isEmpty) {
        _errorMessage = error.message;
        _isOfflineError = error.isOffline;
        _status = MatchesLoadStatus.error;
      } else {
        _isFromCache = true;
        _warningMessage = error.message;
      }
    } catch (_) {
      if (_allMatches.isEmpty) {
        _errorMessage = 'تعذر تحديث المباريات حالياً.';
        _status = MatchesLoadStatus.error;
      } else {
        _warningMessage = 'تعذر التحديث الآن. يتم عرض النسخة المحفوظة.';
      }
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  void setFilter(MatchFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  List<MatchItem> get filteredMatches {
    return _allMatches.where((match) {
      switch (_filter) {
        case MatchFilter.all:
          return true;
        case MatchFilter.today:
          return match.isToday;
        case MatchFilter.live:
          return match.isLive;
        case MatchFilter.finished:
          return match.isFinished;
      }
    }).toList();
  }

  Map<String, List<MatchItem>> get groupedMatches {
    final grouped = <String, List<MatchItem>>{};
    for (final match in filteredMatches) {
      grouped.putIfAbsent(match.league, () => <MatchItem>[]).add(match);
    }
    return grouped;
  }

  int get liveCount => _allMatches.where((m) => m.isLive).length;
}
