import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/time_ago_ar.dart';
import '../../../core/widgets/state_views.dart';
import '../../../view_models/matches_controller.dart';
import '../widgets/match_card.dart';
import '../widgets/matches_shimmer.dart';

class MatchesView extends StatelessWidget {
  const MatchesView({
    super.key,
    required this.matchesController,
  });

  final MatchesController matchesController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: matchesController,
      builder: (context, _) {
        final liveCount = matchesController.liveCount;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                const Text('المباريات والنتائج'),
                if (liveCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: theme.breakingAccent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: theme.breakingAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$liveCount مباشر',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.breakingAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'تحديث المباريات',
                onPressed: matchesController.isRefreshing
                    ? null
                    : () => matchesController.refresh(),
                icon: matchesController.isRefreshing
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.sportsAccent,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded, size: 22),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: _buildBody(context, theme),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ThemeData theme) {
    if (matchesController.status == MatchesLoadStatus.initial ||
        matchesController.status == MatchesLoadStatus.loading) {
      return const MatchesShimmer();
    }

    if (matchesController.status == MatchesLoadStatus.error) {
      return FeedStateView(
        icon: matchesController.isOfflineError
            ? Icons.wifi_off_rounded
            : Icons.sports_score_rounded,
        title: matchesController.isOfflineError
            ? 'لا يوجد اتصال بالإنترنت'
            : 'تعذر تحميل المباريات',
        description: matchesController.errorMessage ??
            'تحقق من اتصالك بالإنترنت ثم حاول مرة أخرى.',
        actionLabel: 'إعادة المحاولة',
        onAction: matchesController.loadInitial,
      );
    }

    final grouped = matchesController.groupedMatches;
    final lastUpdated = matchesController.lastUpdated;

    return RefreshIndicator(
      color: theme.sportsAccent,
      backgroundColor: theme.cardSurface,
      onRefresh: () => matchesController.refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (lastUpdated != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: theme.textMutedColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'آخر تحديث ${formatTimeAgoAr(lastUpdated)} • التوقيت حسب جهازك',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textMutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (matchesController.warningMessage != null &&
              matchesController.isFromCache)
            SliverToBoxAdapter(
              child: OfflineNoticeBanner(
                message: matchesController.warningMessage!,
                onRetry: () => matchesController.refresh(),
              ),
            ),
          SliverToBoxAdapter(
            child: _FilterBar(
              selected: matchesController.filter,
              onSelect: matchesController.setFilter,
            ),
          ),
          if (grouped.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: FeedStateView(
                icon: Icons.event_busy_rounded,
                title: 'لا توجد مباريات مسجلة حالياً',
                description: matchesController.filter == MatchFilter.all
                    ? 'لم تُسجّل مباريات ضمن القائمة الحالية. اسحب للتحديث.'
                    : 'لا توجد مباريات ضمن هذا الفلتر حالياً. جرّب عرض "الكل".',
                actionLabel: matchesController.filter == MatchFilter.all
                    ? 'تحديث'
                    : 'عرض الكل',
                onAction: matchesController.filter == MatchFilter.all
                    ? () => matchesController.refresh()
                    : () => matchesController.setFilter(MatchFilter.all),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              sliver: SliverList.list(
                children: [
                  for (final entry in grouped.entries) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 18,
                            decoration: BoxDecoration(
                              color: theme.sportsAccent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              entry.key,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.chipSurface,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${entry.value.length}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.textSecondaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (var i = 0; i < entry.value.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      MatchCard(match: entry.value[i]),
                    ],
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.onSelect,
  });

  final MatchFilter selected;
  final ValueChanged<MatchFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const filters = [
      (MatchFilter.all, 'الكل'),
      (MatchFilter.today, 'اليوم'),
      (MatchFilter.live, 'المباشرة'),
      (MatchFilter.finished, 'المنتهية'),
    ];

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (value, label) = filters[index];
          final isSelected = selected == value;
          return Material(
            color: isSelected ? theme.sportsAccent : theme.cardSurface,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () => onSelect(value),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? theme.sportsAccent : theme.subtleBorder,
                  ),
                ),
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isSelected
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
