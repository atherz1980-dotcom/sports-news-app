import 'package:share_plus/share_plus.dart';

import '../../data/models/news_article.dart';
import '../constants/app_constants.dart';

abstract final class ShareHelper {
  static String formatArticleShareText(NewsArticle article) {
    final buffer = StringBuffer()
      ..writeln(article.title)
      ..writeln()
      ..writeln('المصدر: ${article.sourceName} • ${article.category}')
      ..writeln(article.articleUrl)
      ..writeln()
      ..write('عبر تطبيق ${AppConstants.appName}');
    return buffer.toString();
  }

  static Future<void> shareArticle(NewsArticle article) async {
    await SharePlus.instance.share(
      ShareParams(
        text: formatArticleShareText(article),
        subject: article.title,
      ),
    );
  }
}
