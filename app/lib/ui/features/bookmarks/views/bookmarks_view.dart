import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/news_article.dart';
import '../../../core/widgets/news_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../../view_models/news_controller.dart';
import '../../detail/views/article_detail_view.dart';

class BookmarksView extends StatelessWidget {
  const BookmarksView({
    super.key,
    required this.newsController,
  });

  final NewsController newsController;

  void _openArticle(BuildContext context, NewsArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArticleDetailView(
          article: article,
          newsController: newsController,
          heroTagPrefix: 'bookmark_image',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: newsController,
      builder: (context, _) {
        final bookmarks = newsController.bookmarks;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                const Text('المحفوظات'),
                if (bookmarks.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.sportsAccent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${bookmarks.length}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.sportsAccent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          body: bookmarks.isEmpty
              ? const FeedStateView(
                  icon: Icons.bookmark_border_rounded,
                  title: 'لا توجد أخبار محفوظة بعد',
                  description:
                      'اضغط على أيقونة الحفظ في أي خبر لقراءته لاحقاً حتى بدون اتصال بالإنترنت.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: bookmarks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final article = bookmarks[index];
                    return NewsCard(
                      article: article,
                      isBookmarked: true,
                      onTap: () => _openArticle(context, article),
                      onToggleBookmark: () async {
                        await newsController.toggleBookmark(article);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تمت إزالة الخبر من المحفوظات.'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}
