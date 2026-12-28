import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/time_ago_ar.dart';
import '../../../../data/models/news_article.dart';
import '../../../core/widgets/breaking_carousel.dart';
import '../../../core/widgets/news_card.dart';
import '../../../core/widgets/shimmer_loaders.dart';
import '../../../core/widgets/state_views.dart';
import '../../../view_models/news_controller.dart';
import '../../../view_models/settings_controller.dart';
import '../../detail/views/article_detail_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    required this.newsController,
    required this.settingsController,
  });

  final NewsController newsController;
  final SettingsController settingsController;

  void _openArticle(
    BuildContext context,
    NewsArticle article, {
    required String heroTagPrefix,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArticleDetailView(
          article: article,
          newsController: newsController,
          heroTagPrefix: heroTagPrefix,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([newsController, settingsController]),
      builder: (context, _) {
        final disabledSources = settingsController.settings.disabledSources;
        final isDark = settingsController.settings.isDarkMode;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: theme.cardSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: theme.subtleBorder),
                  ),
                  child: Icon(
                    Icons.sports_soccer_rounded,
                    size: 19,
                    color: theme.sportsAccent,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: theme.textTheme.titleLarge?.copyWith(height: 1.15),
                    ),
                    if (newsController.lastUpdated != null)
                      Text(
                        'آخر تحديث: ${formatTimeAgoAr(newsController.lastUpdated!)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.textMutedColor,
                          fontSize: 10.5,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: isDark ? 'التبديل للوضع الفاتح' : 'التبديل للوضع الداكن',
                onPressed: settingsController.toggleThemeMode,
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  size: 22,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: _buildBody(context, theme, disabledSources),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ThemeData theme,
    Set<String> disabledSources,
  ) {
    if (newsController.status == FeedLoadStatus.initial ||
        newsController.status == FeedLoadStatus.loading) {
      return const HomeFeedShimmer();
    }

    if (newsController.status == FeedLoadStatus.error) {
      return FeedStateView(
        icon: newsController.isOfflineError
            ? Icons.wifi_off_rounded
            : Icons.cloud_off_rounded,
        title: newsController.isOfflineError
            ? 'لا يوجد اتصال بالإنترنت'
            : 'تعذر تحميل الأخبار',
        description: newsController.errorMessage ??
            'تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى.',
        actionLabel: 'إعادة المحاولة',
        onAction: newsController.loadInitial,
      );
    }

    final breaking = newsController.breakingArticles(disabledSources);
    final feed = newsController.feedArticles(disabledSources);

    if (breaking.isEmpty && feed.isEmpty) {
      return FeedStateView(
        icon: Icons.filter_list_off_rounded,
        title: 'لا توجد أخبار مطابقة',
        description: disabledSources.isNotEmpty
            ? 'قمت بتعطيل جميع المصادر المتاحة حالياً. أعد تفعيل مصدر واحد على الأقل من الإعدادات.'
            : 'لا توجد أخبار متاحة في هذه اللحظة. اسحب للتحديث.',
        actionLabel:
            disabledSources.isNotEmpty ? 'تفعيل جميع المصادر' : 'إعادة المحاولة',
        onAction: disabledSources.isNotEmpty
            ? settingsController.enableAllSources
            : newsController.refresh,
      );
    }

    return RefreshIndicator(
      color: theme.sportsAccent,
      backgroundColor: theme.cardSurface,
      onRefresh: () => newsController.refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (newsController.warningMessage != null &&
              newsController.isFromCache)
            SliverToBoxAdapter(
              child: OfflineNoticeBanner(
                message: newsController.warningMessage!,
                onRetry: () => newsController.refresh(),
              ),
            ),
          if (breaking.isNotEmpty)
            SliverToBoxAdapter(
              child: BreakingCarousel(
                articles: breaking,
                onArticleTap: (article) => _openArticle(
                  context,
                  article,
                  heroTagPrefix: 'breaking_image',
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Row(
                children: [
                  Text('آخر الأخبار', style: theme.textTheme.titleLarge),
                  const Spacer(),
                  Text(
                    '${breaking.length + feed.length} خبر',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textMutedColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.separated(
              itemCount: feed.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final article = feed[index];
                final isSaved = newsController.isBookmarked(article.id);
                return NewsCard(
                  article: article,
                  isBookmarked: isSaved,
                  onTap: () => _openArticle(
                    context,
                    article,
                    heroTagPrefix: 'article_image',
                  ),
                  onToggleBookmark: () async {
                    final saved = await newsController.toggleBookmark(article);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          saved
                              ? 'تم حفظ الخبر في المحفوظات.'
                              : 'تمت إزالة الخبر من المحفوظات.',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
