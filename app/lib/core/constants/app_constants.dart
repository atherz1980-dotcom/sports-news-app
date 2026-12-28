abstract final class AppConstants {
  static const String appName = 'نبض الرياضة';
  static const String appVersion = '1.2.0';
  static const String appTagline = 'تغطية رياضية ومباريات لحظة بلحظة بمعمارية مجانية 100%';

  static const String newsFeedUrl = String.fromEnvironment(
    'NEWS_FEED_URL',
    defaultValue:
        'https://raw.githubusercontent.com/atherz1980-dotcom/sports-news-app/main/public/news.json',
  );

  static const String matchesFeedUrl = String.fromEnvironment(
    'MATCHES_FEED_URL',
    defaultValue:
        'https://raw.githubusercontent.com/atherz1980-dotcom/sports-news-app/main/public/matches.json',
  );

  static const Duration requestTimeout = Duration(seconds: 15);
  static const Duration splashDuration = Duration(milliseconds: 1400);
  static const int breakingNewsCount = 5;
  static const int maxCachedArticles = 100;

  static const String cacheArticlesKey = 'nabd_cached_articles_v1';
  static const String cacheUpdatedAtKey = 'nabd_cached_updated_at_v1';
  static const String cacheMatchesKey = 'nabd_cached_matches_v1';
  static const String cacheMatchesUpdatedAtKey = 'nabd_cached_matches_updated_at_v1';
  static const String bookmarksKey = 'nabd_bookmarks_v1';
  static const String themeModeKey = 'nabd_theme_mode_v1';
  static const String fontScaleKey = 'nabd_font_scale_v1';
  static const String disabledSourcesKey = 'nabd_disabled_sources_v1';
  static const String defaultCategoryKey = 'nabd_default_category_v1';

  static const String topicBreakingNews = 'breaking_news';
  static const String topicSaudiLeague = 'saudi_league';
  static const String topicEuropeanLeagues = 'european_leagues';

  static const String breakingAlertsEnabledKey = 'nabd_breaking_alerts_v1';
  static const String saudiAlertsEnabledKey = 'nabd_saudi_alerts_v1';
  static const String europeanAlertsEnabledKey = 'nabd_european_alerts_v1';

  static const String categoryAll = 'الكل';
  static const List<String> categories = [
    categoryAll,
    'كرة قدم',
    'دوري سعودي',
    'دوريات أوروبية',
    'رياضات أخرى',
  ];

  static const List<String> defaultKnownSources = [
    'العربية رياضة',
    'الجزيرة رياضة',
    'في الجول',
    'يلاكورة',
    'الشرق الأوسط رياضة',
    'فرانس 24 رياضة',
    'CNN بالعربية رياضة',
    'DW رياضة',
    'Sky Sports',
    'BBC Sport',
  ];

  static const double fontScaleSmall = 0.90;
  static const double fontScaleNormal = 1.00;
  static const double fontScaleLarge = 1.15;

  static bool get isPlaceholderFeedUrl =>
      newsFeedUrl.contains('USERNAME/nabd-sport');
}
