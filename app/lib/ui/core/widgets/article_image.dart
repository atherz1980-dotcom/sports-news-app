import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/theme/app_colors.dart';

class ArticleImage extends StatelessWidget {
  const ArticleImage({
    super.key,
    required this.imageUrl,
    this.sourceName = '',
    this.category = '',
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
    this.fit = BoxFit.cover,
    this.isLarge = false,
  });

  final String imageUrl;
  final String sourceName;
  final String category;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final BoxFit fit;
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (imageUrl.trim().isEmpty) {
      return SmartArticleFallback(
        sourceName: sourceName,
        category: category,
        width: width,
        height: height,
        borderRadius: borderRadius,
        isLarge: isLarge,
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 220),
        placeholder: (context, _) => _buildShimmer(theme),
        errorWidget: (context, _, _) => SmartArticleFallback(
          sourceName: sourceName,
          category: category,
          width: width,
          height: height,
          borderRadius: borderRadius,
          isLarge: isLarge,
        ),
      ),
    );
  }

  Widget _buildShimmer(ThemeData theme) {
    final baseColor = theme.isDarkMode
        ? const Color(0xFF1A1D22)
        : const Color(0xFFE5E7EB);
    final highlightColor = theme.isDarkMode
        ? const Color(0xFF282D35)
        : const Color(0xFFF3F4F6);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        width: width,
        height: height,
        color: baseColor,
      ),
    );
  }
}

class SmartArticleFallback extends StatelessWidget {
  const SmartArticleFallback({
    super.key,
    required this.sourceName,
    required this.category,
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
    this.isLarge = false,
  });

  final String sourceName;
  final String category;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final bool isLarge;

  IconData _iconForCategory(String cat) {
    switch (cat) {
      case 'دوري سعودي':
        return Icons.emoji_events_rounded;
      case 'دوريات أوروبية':
        return Icons.sports_soccer_rounded;
      case 'رياضات أخرى':
        return Icons.sports_rounded;
      default:
        return Icons.sports_soccer_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.isDarkMode;

    final gradientColors = isDark
        ? const [Color(0xFF22262E), Color(0xFF14171C), Color(0xFF0C0E11)]
        : const [Color(0xFFE6E9EF), Color(0xFFDCE0E8), Color(0xFFCDD3DD)];

    final fgPrimary = isDark ? const Color(0xFFF1F3F6) : const Color(0xFF14171D);
    final fgMuted = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.07);
    final labelText = sourceName.trim().isNotEmpty ? sourceName.trim() : 'رياضة';

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: gradientColors,
          ),
          border: Border.all(color: theme.subtleBorder, width: 0.8),
          borderRadius: borderRadius,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: isLarge ? -30 : -18,
              bottom: isLarge ? -30 : -18,
              child: Container(
                width: isLarge ? 150 : 72,
                height: isLarge ? 150 : 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: fgMuted,
                    width: isLarge ? 2 : 1.4,
                  ),
                ),
              ),
            ),
            Positioned(
              right: isLarge ? -20 : -14,
              top: isLarge ? -20 : -14,
              child: Icon(
                _iconForCategory(category),
                size: isLarge ? 110 : 50,
                color: fgMuted,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isLarge ? 20 : 8,
                vertical: isLarge ? 16 : 8,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(isLarge ? 12 : 6),
                    decoration: BoxDecoration(
                      color: theme.sportsAccent.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.sportsAccent.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      _iconForCategory(category),
                      size: isLarge ? 28 : 18,
                      color: theme.sportsAccent,
                    ),
                  ),
                  SizedBox(height: isLarge ? 12 : 6),
                  Text(
                    labelText,
                    maxLines: isLarge ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: (isLarge
                            ? theme.textTheme.titleMedium
                            : theme.textTheme.labelSmall)
                        ?.copyWith(
                      color: fgPrimary,
                      fontWeight: FontWeight.w800,
                      fontVariations: const [FontVariation('wght', 800)],
                      fontSize: isLarge ? 16 : 10.5,
                      height: 1.2,
                    ),
                  ),
                  if (isLarge && category.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: fgMuted,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        category,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.textSecondaryColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
