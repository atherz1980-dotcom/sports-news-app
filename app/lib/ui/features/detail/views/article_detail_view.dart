import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/time_ago_ar.dart';
import '../../../../core/utils/url_launcher_helper.dart';
import '../../../../data/models/news_article.dart';
import '../../../core/widgets/article_image.dart';
import '../../../view_models/news_controller.dart';

class ArticleDetailView extends StatelessWidget {
  const ArticleDetailView({
    super.key,
    required this.article,
    required this.newsController,
    required this.heroTagPrefix,
  });

  final NewsArticle article;
  final NewsController newsController;
  final String heroTagPrefix;

  Future<void> _openSourceArticle(BuildContext context) async {
    final opened = await UrlLauncherHelper.openInAppBrowser(article.articleUrl);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر فتح رابط الخبر. تأكد من توفر متصفح على جهازك.'),
        ),
      );
    }
  }

  Future<void> _shareArticle() async {
    final text = '${article.title}\n\n'
        'المصدر: ${article.sourceName}\n'
        '${article.articleUrl}';
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: article.title,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBreaking = isBreakingArticle(article.publishedAt);
    final titleDir = detectTextDirection(article.title);
    final summaryDir = detectTextDirection(article.summary);

    return ListenableBuilder(
      listenable: newsController,
      builder: (context, _) {
        final isSaved = newsController.isBookmarked(article.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(
              article.sourceName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
            actions: [
              IconButton(
                tooltip: isSaved ? 'إزالة من المحفوظات' : 'حفظ في المحفوظات',
                onPressed: () async {
                  final saved = await newsController.toggleBookmark(article);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        saved
                            ? 'تم حفظ الخبر للقراءة بدون إنترنت.'
                            : 'تمت إزالة الخبر من المحفوظات.',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved
                      ? theme.sportsAccent
                      : theme.colorScheme.onSurface,
                ),
              ),
              IconButton(
                tooltip: 'مشاركة الخبر',
                onPressed: _shareArticle,
                icon: const Icon(Icons.share_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (article.hasImage) ...[
                          Hero(
                            tag: '${heroTagPrefix}_${article.id}',
                            child: ArticleImage(
                              imageUrl: article.imageUrl,
                              width: double.infinity,
                              height: 240,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (isBreaking)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.breakingAccent
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'خبر عاجل',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.breakingAccent,
                                  ),
                                ),
                              ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: theme.chipSurface,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                article.category,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.sportsAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Directionality(
                          textDirection: titleDir,
                          child: Text(
                            article.title,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(
                              Icons.public_rounded,
                              size: 16,
                              color: theme.textMutedColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              article.sourceName,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.textSecondaryColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                '•',
                                style: TextStyle(color: theme.textMutedColor),
                              ),
                            ),
                            Icon(
                              Icons.schedule_rounded,
                              size: 15,
                              color: theme.textMutedColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              formatTimeAgoAr(article.publishedAt),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.textMutedColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Divider(color: theme.subtleBorder),
                        const SizedBox(height: 18),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.cardSurface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: theme.subtleBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ملخص الخبر',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.sportsAccent,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Directionality(
                                textDirection: summaryDir,
                                child: Text(
                                  article.summary,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: theme.chipSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: theme.subtleBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                size: 18,
                                color: theme.textSecondaryColor,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'احتراماً لحقوق النشر، يعرض التطبيق ملخص الخبر فقط. لقراءة المقال الكامل اضغط على الزر أدناه لفتحه مباشرة من مصدره الأصلي داخل المتصفح المدمج.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.textSecondaryColor,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: BoxDecoration(
                    color: theme.cardSurface,
                    border: Border(top: BorderSide(color: theme.subtleBorder)),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () => _openSourceArticle(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.sportsAccent,
                        foregroundColor: theme.isDarkMode
                            ? const Color(0xFF042117)
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.open_in_browser_rounded, size: 22),
                      label: Text(
                        'اقرأ الخبر كاملاً من المصدر',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.isDarkMode
                              ? const Color(0xFF042117)
                              : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
