import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../models/news_article.dart';

class NewsFetchException implements Exception {
  const NewsFetchException(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  String toString() => message;
}

class NewsApiService {
  NewsApiService({http.Client? client, String? feedUrl})
      : _client = client ?? http.Client(),
        _feedUrl = feedUrl ?? AppConstants.newsFeedUrl;

  final http.Client _client;
  final String _feedUrl;

  Future<List<NewsArticle>> fetchLatestNews() async {
    final uri = Uri.tryParse(_feedUrl);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw const NewsFetchException(
        'رابط مصدر الأخبار غير صالح. تأكد من إعداد NEWS_FEED_URL.',
      );
    }

    try {
      final response = await _client
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Cache-Control': 'no-cache',
            },
          )
          .timeout(AppConstants.requestTimeout);

      if (response.statusCode != 200) {
        if (response.statusCode == 404 && AppConstants.isPlaceholderFeedUrl) {
          throw const NewsFetchException(
            'لم يتم ربط رابط مستودع GitHub بعد. حدّث newsFeedUrl في AppConstants.',
          );
        }
        throw NewsFetchException(
          'تعذر تحميل الأخبار حالياً (رمز الحالة ${response.statusCode}).',
        );
      }

      final decodedBody = utf8.decode(response.bodyBytes);
      final dynamic parsed = jsonDecode(decodedBody);

      final List<dynamic> rawItems;
      if (parsed is List<dynamic>) {
        rawItems = parsed;
      } else if (parsed is Map<String, dynamic> &&
          parsed['articles'] is List<dynamic>) {
        rawItems = parsed['articles'] as List<dynamic>;
      } else {
        throw const NewsFetchException('تنسيق ملف الأخبار غير متوقع.');
      }

      final articles = <NewsArticle>[];
      for (final entry in rawItems) {
        if (entry is Map<String, dynamic>) {
          final article = NewsArticle.fromJson(entry);
          if (article.id.isNotEmpty &&
              article.title.isNotEmpty &&
              article.articleUrl.isNotEmpty) {
            articles.add(article);
          }
        }
      }

      articles.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      return articles.take(AppConstants.maxCachedArticles).toList();
    } on SocketException {
      throw const NewsFetchException(
        'لا يوجد اتصال بالإنترنت. تحقق من الشبكة ثم أعد المحاولة.',
        isOffline: true,
      );
    } on TimeoutException {
      throw const NewsFetchException(
        'انتهت مهلة الاتصال بالخادم. حاول مرة أخرى.',
        isOffline: true,
      );
    } on FormatException {
      throw const NewsFetchException('تعذر قراءة بيانات الأخبار الواردة.');
    } on http.ClientException {
      throw const NewsFetchException(
        'تعذر الوصول إلى خادم الأخبار. تحقق من اتصالك بالإنترنت.',
        isOffline: true,
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
