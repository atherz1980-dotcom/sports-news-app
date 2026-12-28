import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/match_item.dart';

class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.match,
  });

  final MatchItem match;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = match.isLive
        ? theme.sportsAccent
        : (match.isFinished ? theme.textMutedColor : theme.textSecondaryColor);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: theme.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: match.isLive
              ? theme.sportsAccent.withValues(alpha: 0.45)
              : theme.subtleBorder,
          width: match.isLive ? 1.2 : 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TeamColumn(
              name: match.homeTeam,
              logoUrl: match.homeLogo,
            ),
          ),
          SizedBox(
            width: 108,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (match.isUpcoming) ...[
                  Text(
                    match.formattedLocalKickoff,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontVariations: const [FontVariation('wght', 800)],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    match.formattedLocalDate,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.textMutedColor,
                    ),
                  ),
                ] else ...[
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${match.homeScore ?? 0}  -  ${match.awayScore ?? 0}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontVariations: const [FontVariation('wght', 800)],
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: match.isLive
                        ? theme.sportsAccent.withValues(alpha: 0.14)
                        : theme.chipSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (match.isLive) ...[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: theme.breakingAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        match.isLive
                            ? 'مباشر'
                            : (match.isFinished ? 'انتهت' : 'لم تبدأ'),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: statusColor,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _TeamColumn(
              name: match.awayTeam,
              logoUrl: match.awayLogo,
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({
    required this.name,
    required this.logoUrl,
  });

  final String name;
  final String logoUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TeamLogo(logoUrl: logoUrl, teamName: name),
        const SizedBox(height: 8),
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontVariations: const [FontVariation('wght', 700)],
            height: 1.25,
          ),
        ),
      ],
    );
  }
}

class _TeamLogo extends StatelessWidget {
  const _TeamLogo({
    required this.logoUrl,
    required this.teamName,
  });

  final String logoUrl;
  final String teamName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (logoUrl.trim().isEmpty) {
      return _buildFallback(theme);
    }
    return Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.chipSurface,
        shape: BoxShape.circle,
        border: Border.all(color: theme.subtleBorder),
      ),
      child: CachedNetworkImage(
        imageUrl: logoUrl,
        fit: BoxFit.contain,
        placeholder: (_, _) => const SizedBox.shrink(),
        errorWidget: (_, _, _) => Icon(
          Icons.shield_outlined,
          size: 20,
          color: theme.textMutedColor,
        ),
      ),
    );
  }

  Widget _buildFallback(ThemeData theme) {
    final initial = teamName.trim().isNotEmpty
        ? teamName.trim().characters.first.toUpperCase()
        : '?';
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.chipSurface,
        shape: BoxShape.circle,
        border: Border.all(color: theme.subtleBorder),
      ),
      child: Text(
        initial,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.textSecondaryColor,
        ),
      ),
    );
  }
}
