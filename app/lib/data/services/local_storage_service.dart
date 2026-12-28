import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../models/app_settings.dart';
import '../models/match_item.dart';
import '../models/news_article.dart';

class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  Future<void> saveCachedArticles(
    List<NewsArticle> articles, {
    DateTime? updatedAt,
  }) async {
    final encoded = jsonEncode(articles.map((a) => a.toJson()).toList());
    await _prefs.setString(AppConstants.cacheArticlesKey, encoded);
    await _prefs.setString(
      AppConstants.cacheUpdatedAtKey,
      (updatedAt ?? DateTime.now()).toUtc().toIso8601String(),
    );
  }

  List<NewsArticle> loadCachedArticles() {
    final raw = _prefs.getString(AppConstants.cacheArticlesKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(NewsArticle.fromJson)
          .where((a) => a.id.isNotEmpty && a.title.isNotEmpty)
          .toList();
    } on FormatException {
      return const [];
    }
  }

  DateTime? loadCacheUpdatedAt() {
    final raw = _prefs.getString(AppConstants.cacheUpdatedAtKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  Future<void> saveCachedMatches(
    List<MatchItem> matches, {
    DateTime? updatedAt,
  }) async {
    final encoded = jsonEncode(matches.map((m) => m.toJson()).toList());
    await _prefs.setString(AppConstants.cacheMatchesKey, encoded);
    await _prefs.setString(
      AppConstants.cacheMatchesUpdatedAtKey,
      (updatedAt ?? DateTime.now()).toUtc().toIso8601String(),
    );
  }

  List<MatchItem> loadCachedMatches() {
    final raw = _prefs.getString(AppConstants.cacheMatchesKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(MatchItem.fromJson)
          .where(
            (m) =>
                m.id.isNotEmpty &&
                m.homeTeam.isNotEmpty &&
                m.awayTeam.isNotEmpty,
          )
          .toList();
    } on FormatException {
      return const [];
    }
  }

  DateTime? loadMatchesUpdatedAt() {
    final raw = _prefs.getString(AppConstants.cacheMatchesUpdatedAtKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  Future<void> clearArticleCache() async {
    await _prefs.remove(AppConstants.cacheArticlesKey);
    await _prefs.remove(AppConstants.cacheUpdatedAtKey);
    await _prefs.remove(AppConstants.cacheMatchesKey);
    await _prefs.remove(AppConstants.cacheMatchesUpdatedAtKey);
  }

  List<NewsArticle> loadBookmarks() {
    final raw = _prefs.getString(AppConstants.bookmarksKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(NewsArticle.fromJson)
          .where((a) => a.id.isNotEmpty && a.title.isNotEmpty)
          .toList();
    } on FormatException {
      return const [];
    }
  }

  Future<void> saveBookmarks(List<NewsArticle> bookmarks) async {
    final encoded = jsonEncode(bookmarks.map((a) => a.toJson()).toList());
    await _prefs.setString(AppConstants.bookmarksKey, encoded);
  }

  AppSettings loadSettings() {
    final themeValue = _prefs.getString(AppConstants.themeModeKey);
    final themeMode = themeValue == 'light' ? ThemeMode.light : ThemeMode.dark;

    final fontScale = _prefs.getDouble(AppConstants.fontScaleKey) ??
        AppConstants.fontScaleNormal;

    final disabledList =
        _prefs.getStringList(AppConstants.disabledSourcesKey) ?? const [];

    final breakingAlertsEnabled =
        _prefs.getBool(AppConstants.breakingAlertsEnabledKey) ?? false;
    final saudiAlertsEnabled =
        _prefs.getBool(AppConstants.saudiAlertsEnabledKey) ?? false;
    final europeanAlertsEnabled =
        _prefs.getBool(AppConstants.europeanAlertsEnabledKey) ?? false;

    final rawDefaultCategory =
        _prefs.getString(AppConstants.defaultCategoryKey);
    final defaultCategory = (rawDefaultCategory != null &&
            AppConstants.categories.contains(rawDefaultCategory))
        ? rawDefaultCategory
        : AppConstants.categoryAll;

    return AppSettings(
      themeMode: themeMode,
      fontScale: fontScale,
      disabledSources: disabledList.toSet(),
      breakingAlertsEnabled: breakingAlertsEnabled,
      saudiAlertsEnabled: saudiAlertsEnabled,
      europeanAlertsEnabled: europeanAlertsEnabled,
      defaultCategory: defaultCategory,
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(
      AppConstants.themeModeKey,
      settings.isDarkMode ? 'dark' : 'light',
    );
    await _prefs.setDouble(AppConstants.fontScaleKey, settings.fontScale);
    await _prefs.setStringList(
      AppConstants.disabledSourcesKey,
      settings.disabledSources.toList(),
    );
    await _prefs.setBool(
      AppConstants.breakingAlertsEnabledKey,
      settings.breakingAlertsEnabled,
    );
    await _prefs.setBool(
      AppConstants.saudiAlertsEnabledKey,
      settings.saudiAlertsEnabled,
    );
    await _prefs.setBool(
      AppConstants.europeanAlertsEnabledKey,
      settings.europeanAlertsEnabled,
    );
    await _prefs.setString(
      AppConstants.defaultCategoryKey,
      settings.defaultCategory,
    );
  }
}
