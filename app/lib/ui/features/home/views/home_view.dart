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

class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.newsController,
    required this.settingsController,
  });

  final NewsController newsController;
  final SettingsController settingsController;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;
  String _searchQuery = '';
  String? _activeCategoryOverride;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _isSearching = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocusNode.requestFocus();
    });
  }

  void _closeSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _isSearching = false;
      _searchQuery = '';
    });
  }

  void _openArticle(
    BuildContext context,
    NewsArticle article, {
    required String heroTagPrefix,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArticleDetailView(
          article: article,
          newsController: widget.newsController,
          heroTagPrefix: heroTagPrefix,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable:
          Listenable.merge([widget.newsController, widget.settingsController]),
      builder: (context, _) {
        final settings = widget.settingsController.settings;
        final disabledSources = settings.disabledSources;
        final activeCategory =
            _activeCategoryOverride ?? settings.defaultCategory;
        final isDark = settings.isDarkMode;

        return Scaffold(
          appBar: _isSearching
              ? _buildSearchAppBar(theme)
              : _buildDefaultAppBar(theme, isDark),
          body: _buildBody(
            context,
            theme,
            disabledSources,
            activeCategory,
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildDefaultAppBar(ThemeData theme, bool isDark) {
    return AppBar(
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
          Text(
            AppConstants.appName,
            style: theme.textTheme.titleLarge?.copyWith(height: 1.15),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'بحث في الأخبار',
          onPressed: _openSearch,
          icon: const Icon(Icons.search_rounded, size: 22),
        ),
        IconButton(
          tooltip: isDark ? 'التبديل للوضع الفاتح' : 'التبديل للوضع الداكن',
          onPressed: widget.settingsController.toggleThemeMode,
          icon: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            size: 22,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  PreferredSizeWidget _buildSearchAppBar(ThemeData theme) {
    return AppBar(
      leading: IconButton(
        tooltip: 'إغلاق البحث',
        onPressed: _closeSearch,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      titleSpacing: 0,
      title: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: (value) => setState(() => _searchQuery = value),
        textInputAction: TextInputAction.search,
        style: theme.textTheme.bodyLarge?.copyWith(height: 1.3),
        decoration: InputDecoration(
          hintText: 'ابحث بالعنوان، الملخص، المصدر، أو البطولة...',
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.textMutedColor,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
      actions: [
        if (_searchQuery.isNotEmpty)
          IconButton(
            tooltip: 'مسح النص',
            onPressed: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    ThemeData theme,
    Set<String> disabledSources,
    String activeCategory,
  ) {
    if (widget.newsController.status == FeedLoadStatus.initial ||
        widget.newsController.status == FeedLoadStatus.loading) {
      return const HomeFeedShimmer();
    }

    if (widget.newsController.status == FeedLoadStatus.error) {
      return FeedStateView(
        icon: widget.newsController.isOfflineError
            ? Icons.wifi_off_rounded
            : Icons.cloud_off_rounded,
        title: widget.newsController.isOfflineError
            ? 'لا يوجد اتصال بالإنترنت'
            : 'تعذر تحميل الأخبار',
        description: widget.newsController.errorMessage ??
            'تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى.',
        actionLabel: 'إعادة المحاولة',
        onAction: widget.newsController.loadInitial,
      );
    }

    if (_isSearching && _searchQuery.trim().isNotEmpty) {
      return _buildSearchResults(context, theme, disabledSources);
    }

    final breaking = widget.newsController.breakingArticles(
      disabledSources,
      category: activeCategory,
    );
    final feed = widget.newsController.feedArticles(
      disabledSources,
      category: activeCategory,
    );

    final latestTimestamp = widget.newsController.latestFeedTimestamp;
    final tickerHeadline =
        breaking.isNotEmpty ? breaking.first : (feed.isNotEmpty ? feed.first : null);

    return RefreshIndicator(
      color: theme.sportsAccent,
      backgroundColor: theme.cardSurface,
      onRefresh: () => widget.newsController.refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _StatusTickerStrip(
              lastUpdated: latestTimestamp,
              isRefreshing: widget.newsController.isRefreshing,
              tickerArticle: tickerHeadline,
              onRefresh: () => widget.newsController.refresh(),
              onTickerTap: tickerHeadline == null
                  ? null
                  : () => _openArticle(
                        context,
                        tickerHeadline,
                        heroTagPrefix: 'breaking_image',
                      ),
            ),
          ),
          SliverToBoxAdapter(
            child: _CategoryQuickBar(
              selectedCategory: activeCategory,
              onSelected: (category) {
                setState(() => _activeCategoryOverride = category);
              },
            ),
          ),
          if (widget.newsController.warningMessage != null &&
              widget.newsController.isFromCache)
            SliverToBoxAdapter(
              child: OfflineNoticeBanner(
                message: widget.newsController.warningMessage!,
                onRetry: () => widget.newsController.refresh(),
              ),
            ),
          if (breaking.isEmpty && feed.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: FeedStateView(
                icon: Icons.filter_list_off_rounded,
                title: 'لا توجد أخبار مطابقة',
                description: activeCategory != AppConstants.categoryAll
                    ? 'لا توجد أخبار متاحة حالياً ضمن تصنيف "$activeCategory".'
                    : disabledSources.isNotEmpty
                        ? 'قمت بتعطيل جميع المصادر المتاحة حالياً. أعد تفعيل مصدر واحد على الأقل من الإعدادات.'
                        : 'لا توجد أخبار متاحة في هذه اللحظة. اسحب للتحديث.',
                actionLabel: activeCategory != AppConstants.categoryAll
                    ? 'عرض كل الأخبار'
                    : disabledSources.isNotEmpty
                        ? 'تفعيل جميع المصادر'
                        : 'إعادة المحاولة',
                onAction: activeCategory != AppConstants.categoryAll
                    ? () => setState(
                          () => _activeCategoryOverride =
                              AppConstants.categoryAll,
                        )
                    : disabledSources.isNotEmpty
                        ? widget.settingsController.enableAllSources
                        : widget.newsController.refresh,
              ),
            )
          else ...[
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
                    Text(
                      activeCategory == AppConstants.categoryAll
                          ? 'آخر الأخبار'
                          : 'آخر أخبار $activeCategory',
                      style: theme.textTheme.titleLarge,
                    ),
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
                  final isSaved =
                      widget.newsController.isBookmarked(article.id);
                  return NewsCard(
                    article: article,
                    isBookmarked: isSaved,
                    onTap: () => _openArticle(
                      context,
                      article,
                      heroTagPrefix: 'article_image',
                    ),
                    onToggleBookmark: () async {
                      final saved =
                          await widget.newsController.toggleBookmark(article);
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
        ],
      ),
    );
  }

  Widget _buildSearchResults(
    BuildContext context,
    ThemeData theme,
    Set<String> disabledSources,
  ) {
    final results = widget.newsController.filterArticles(
      disabledSources: disabledSources,
      query: _searchQuery,
    );

    if (results.isEmpty) {
      return FeedStateView(
        icon: Icons.search_off_rounded,
        title: 'لا توجد نتائج مطابقة',
        description:
            'لم نجد أخباراً تطابق "$_searchQuery". جرّب البحث باسم نادي أو لاعب أو مصدر آخر.',
        actionLabel: 'مسح البحث',
        onAction: () {
          _searchController.clear();
          setState(() => _searchQuery = '');
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Text(
                'نتائج البحث الفوري',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.sportsAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${results.length}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.sportsAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: results.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final article = results[index];
              final isSaved = widget.newsController.isBookmarked(article.id);
              return NewsCard(
                article: article,
                isBookmarked: isSaved,
                onTap: () => _openArticle(
                  context,
                  article,
                  heroTagPrefix: 'article_image',
                ),
                onToggleBookmark: () =>
                    widget.newsController.toggleBookmark(article),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StatusTickerStrip extends StatelessWidget {
  const _StatusTickerStrip({
    required this.lastUpdated,
    required this.isRefreshing,
    required this.tickerArticle,
    required this.onRefresh,
    required this.onTickerTap,
  });

  final DateTime? lastUpdated;
  final bool isRefreshing;
  final NewsArticle? tickerArticle;
  final VoidCallback onRefresh;
  final VoidCallback? onTickerTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final updatedLabel = lastUpdated != null
        ? 'آخر تحديث ${formatTimeAgoAr(lastUpdated!)}'
        : 'جاهز للتحديث';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: theme.cardSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.subtleBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: theme.sportsAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  updatedLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.textSecondaryColor,
                  ),
                ),
                if (tickerArticle != null) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Container(
                      width: 1,
                      height: 14,
                      color: theme.subtleBorder,
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: onTickerTap,
                      borderRadius: BorderRadius.circular(6),
                      child: Row(
                        children: [
                          Text(
                            'عاجل:',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.breakingAccent,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Directionality(
                              textDirection:
                                  detectTextDirection(tickerArticle!.title),
                              child: Text(
                                tickerArticle!.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else
                  const Spacer(),
                const SizedBox(width: 6),
                InkWell(
                  onTap: isRefreshing ? null : onRefresh,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: isRefreshing
                        ? SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.sportsAccent,
                            ),
                          )
                        : Icon(
                            Icons.refresh_rounded,
                            size: 18,
                            color: theme.sportsAccent,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryQuickBar extends StatelessWidget {
  const _CategoryQuickBar({
    required this.selectedCategory,
    required this.onSelected,
  });

  final String selectedCategory;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: AppConstants.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = AppConstants.categories[index];
          final selected = selectedCategory == category;
          return Material(
            color: selected
                ? theme.sportsAccent
                : theme.cardSurface,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: () => onSelected(category),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? theme.sportsAccent : theme.subtleBorder,
                  ),
                ),
                child: Text(
                  category,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? (theme.isDarkMode
                            ? const Color(0xFF042117)
                            : Colors.white)
                        : theme.textSecondaryColor,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
