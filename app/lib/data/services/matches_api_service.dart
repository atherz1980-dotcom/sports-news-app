import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../models/match_item.dart';
import 'news_api_service.dart';

class MatchesApiService {
  MatchesApiService({http.Client? client, String? feedUrl})
      : _client = client ?? http.Client(),
        _feedUrl = feedUrl ?? AppConstants.matchesFeedUrl;

  final http.Client _client;
  final String _feedUrl;

  Future<List<MatchItem>> fetchMatches() async {
    final uri = Uri.tryParse(_feedUrl);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw const NewsFetchException('رابط المباريات غير صالح.');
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
        throw NewsFetchException(
          'تعذر تحميل المباريات حالياً (رمز الحالة ${response.statusCode}).',
        );
      }

      final dynamic parsed = jsonDecode(utf8.decode(response.bodyBytes));
      if (parsed is! List<dynamic>) {
        throw const NewsFetchException('تنسيق ملف المباريات غير متوقع.');
      }

      return parsed
          .whereType<Map<String, dynamic>>()
          .map(MatchItem.fromJson)
          .where(
            (m) =>
                m.id.isNotEmpty &&
                m.homeTeam.isNotEmpty &&
                m.awayTeam.isNotEmpty,
          )
          .toList();
    } on SocketException {
      throw const NewsFetchException(
        'لا يوجد اتصال بالإنترنت. تحقق من الشبكة ثم أعد المحاولة.',
        isOffline: true,
      );
    } on TimeoutException {
      throw const NewsFetchException(
        'انتهت مهلة الاتصال بخادم المباريات.',
        isOffline: true,
      );
    } on FormatException {
      throw const NewsFetchException('تعذر قراءة بيانات المباريات الواردة.');
    } on http.ClientException {
      throw const NewsFetchException(
        'تعذر الوصول إلى خادم المباريات.',
        isOffline: true,
      );
    }
  }

  void dispose() => _client.close();
}
