import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/theme/app_colors.dart';

class ArticleImage extends StatelessWidget {
  const ArticleImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
    this.fit = BoxFit.cover,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (imageUrl.trim().isEmpty) {
      return _buildFallback(theme);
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
        errorWidget: (context, _, _) => _buildFallback(theme),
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

  Widget _buildFallback(ThemeData theme) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: theme.chipSurface,
        borderRadius: borderRadius,
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.sports_soccer_rounded,
        size: 28,
        color: theme.textMutedColor.withValues(alpha: 0.65),
      ),
    );
  }
}
