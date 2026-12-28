import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/news_article.dart';
import '../../../core/widgets/news_card.dart';
import '../../../core/widgets/shimmer_loaders.dart';
import '../../../core/widgets/state_views.dart';
import '../../../view_models/news_controller.dart';
import '../../../view_models/settings_controller.dart';
import '../../detail/views/article_detail_view.dart';

class DiscoverView extends StatefulWidget {
  const DiscoverView({
    super.key,
    required this.newsController,
    required this.settingsController,
  });

  final NewsController newsController;
  final SettingsController settingsController;

  @override
  State<DiscoverView> createState() => _DiscoverViewState();
}

class _DiscoverViewState extends State<DiscoverView> {
  final TextEditingController _searchController = TextEditingController();
  late String _selectedCategory;
  String? _selectedSource;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.settingsController.settings.defaultCategory;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openArticle(BuildContext context, NewsArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArticleDetailView(
          article: article,
          newsController: widget.newsController,
          heroTagPrefix: 'article_image',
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
        final disabledSources =
            widget.settingsController.settings.disabledSources;
        final sources = widget.newsController
            .availableSources()
            .where((src) => !disabledSources.contains(src))
            .toList();

        if (_selectedSource != null && !sources.contains(_selectedSource)) {
          _selectedSource = null;
        }

        final filtered = widget.newsController.filterArticles(
          disabledSources: disabledSources,
          category: _selectedCategory,
          sourceName: _selectedSource,
          query: _query,
        );

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: const Text('المصادر والتصنيفات'),
          ),
          body: widget.newsController.status == FeedLoadStatus.loading
              ? const HomeFeedShimmer()
              : widget.newsController.status == FeedLoadStatus.error &&
                      widget.newsController.allArticles.isEmpty
                  ? FeedStateView(
                      icon: Icons.wifi_off_rounded,
                      title: 'تعذر تحميل الأخبار',
                      description: widget.newsController.errorMessage ??
                          'تحقق من اتصالك بالإنترنت ثم أعد المحاولة.',
                      actionLabel: 'إعادة المحاولة',
                      onAction: widget.newsController.loadInitial,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            decoration: InputDecoration(
                              hintText: 'ابحث عن خبر أو نادي أو مصدر...',
                              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.textMutedColor,
                              ),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: theme.textMutedColor,
                              ),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _query = '');
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    )
                                  : null,
                              filled: true,
                              fillColor: theme.cardSurface,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                    BorderSide(color: theme.subtleBorder),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                    BorderSide(color: theme.subtleBorder),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                    BorderSide(color: theme.sportsAccent),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: AppConstants.categories.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final category = AppConstants.categories[index];
                              final selected = _selectedCategory == category;
                              return _FilterPill(
                                label: category,
                                selected: selected,
                                accentColor: theme.sportsAccent,
                                onTap: () => setState(
                                  () => _selectedCategory = category,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: sources.length + 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final isAll = index == 0;
                              final label =
                                  isAll ? 'كل المصادر' : sources[index - 1];
                              final selected = isAll
                                  ? _selectedSource == null
                                  : _selectedSource == label;
                              return _FilterPill(
                                label: label,
                                selected: selected,
                                isSecondary: true,
                                accentColor: theme.sportsAccent,
                                onTap: () => setState(
                                  () => _selectedSource = isAll ? null : label,
                                ),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                          child: Row(
                            children: [
                              Text(
                                'النتائج (${filtered.length})',
                                style: theme.textTheme.labelMedium,
                              ),
                              const Spacer(),
                              if (_selectedCategory !=
                                      AppConstants.categoryAll ||
                                  _selectedSource != null ||
                                  _query.isNotEmpty)
                                TextButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _selectedCategory =
                                          AppConstants.categoryAll;
                                      _selectedSource = null;
                                      _query = '';
                                    });
                                  },
                                  child: Text(
                                    'مسح الفلاتر',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(color: theme.sportsAccent),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: filtered.isEmpty
                              ? const FeedStateView(
                                  icon: Icons.search_off_rounded,
                                  title: 'لا توجد نتائج مطابقة',
                                  description:
                                      'جرّب اختيار تصنيف آخر أو إزالة كلمة البحث.',
                                )
                              : ListView.separated(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final article = filtered[index];
                                    return NewsCard(
                                      article: article,
                                      isBookmarked: widget.newsController
                                          .isBookmarked(article.id),
                                      onTap: () =>
                                          _openArticle(context, article),
                                      onToggleBookmark: () => widget
                                          .newsController
                                          .toggleBookmark(article),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
        );
      },
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
    this.isSecondary = false,
  });

  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;
  final bool isSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = selected
        ? (isSecondary ? accentColor.withValues(alpha: 0.16) : accentColor)
        : theme.cardSurface;
    final fgColor = selected
        ? (isSecondary
            ? accentColor
            : (theme.isDarkMode ? const Color(0xFF042117) : Colors.white))
        : theme.textSecondaryColor;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isSecondary ? 12 : 14,
            vertical: isSecondary ? 6 : 8,
          ),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? accentColor : theme.subtleBorder,
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: fgColor),
          ),
        ),
      ),
    );
  }
}
