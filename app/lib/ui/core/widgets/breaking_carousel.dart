import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/time_ago_ar.dart';
import '../../../data/models/news_article.dart';
import 'article_image.dart';

class BreakingCarousel extends StatelessWidget {
  const BreakingCarousel({
    super.key,
    required this.articles,
    required this.onArticleTap,
  });

  final List<NewsArticle> articles;
  final ValueChanged<NewsArticle> onArticleTap;

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: theme.breakingAccent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'أهم العناوين والعاجل',
                style: theme.textTheme.titleLarge,
              ),
            ],
          ),
        ),
        SizedBox(
          height: 226,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: articles.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final article = articles[index];
              final isBreaking = isBreakingArticle(article.publishedAt);
              final titleDir = detectTextDirection(article.title);

              return SizedBox(
                width: 300,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onArticleTap(article),
                    borderRadius: BorderRadius.circular(20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: 'breaking_image_${article.id}',
                            child: ArticleImage(
                              imageUrl: article.imageUrl,
                              sourceName: article.sourceName,
                              category: article.category,
                              isLarge: true,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0x22000000),
                                  Color(0x88000000),
                                  Color(0xEE0A0B0D),
                                ],
                                stops: [0.0, 0.45, 1.0],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Row(
                              children: [
                                if (isBreaking) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.breakingAccent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'عاجل',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                    ),
                                  ),
                                  child: Text(
                                    article.category,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            right: 14,
                            left: 14,
                            bottom: 14,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Directionality(
                                  textDirection: titleDir,
                                  child: Text(
                                    article.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      color: Colors.white,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      article.sourceName,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: const Color(0xFFD5D9E0),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      '•',
                                      style:
                                          TextStyle(color: Color(0xFF9AA1AC)),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      formatTimeAgoAr(article.publishedAt),
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: const Color(0xFFB5BCC7),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
