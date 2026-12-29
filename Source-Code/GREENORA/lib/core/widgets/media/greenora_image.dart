import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Unified image widget supporting cached remote URLs (`CachedNetworkImage`),
/// local bundled assets, Material 3 loading indicators, and layered fallbacks.
class GreenoraImage extends StatelessWidget {
  const GreenoraImage({
    super.key,
    this.assetPath,
    this.networkUrl,
    this.fallbackAsset,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.fallbackIcon = Icons.eco_outlined,
    this.memCacheWidth,
    this.memCacheHeight,
    this.semanticLabel,
  }) : assert(
          assetPath != null || networkUrl != null,
          'Provide either assetPath or networkUrl.',
        );

  final String? assetPath;
  final String? networkUrl;
  final String? fallbackAsset;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<GreenoraPalette>()!;

    Widget content;
    final url = networkUrl;
    if (url != null && url.isNotEmpty) {
      content = CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        memCacheWidth: memCacheWidth,
        memCacheHeight: memCacheHeight,
        fadeInDuration: const Duration(milliseconds: 260),
        placeholder: (context, _) => _LoadingPlaceholder(
          palette: palette,
          width: width,
          height: height,
        ),
        errorWidget: (context, _, _) {
          final fallback = fallbackAsset ?? assetPath;
          if (fallback != null && fallback.isNotEmpty) {
            return _buildAssetImage(fallback, palette);
          }
          return _BotanicalFallback(
            palette: palette,
            width: width,
            height: height,
            icon: fallbackIcon,
          );
        },
      );
    } else {
      content = _buildAssetImage(assetPath!, palette);
    }

    if (semanticLabel != null) {
      content = Semantics(label: semanticLabel, image: true, child: content);
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }

  Widget _buildAssetImage(String path, GreenoraPalette palette) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) {
          return child;
        }
        return _LoadingPlaceholder(
          palette: palette,
          width: width,
          height: height,
        );
      },
      errorBuilder: (context, _, _) => _BotanicalFallback(
        palette: palette,
        width: width,
        height: height,
        icon: fallbackIcon,
      ),
    );
  }
}

class _LoadingPlaceholder extends StatelessWidget {
  const _LoadingPlaceholder({
    required this.palette,
    this.width,
    this.height,
  });

  final GreenoraPalette palette;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: palette.creamSurface,
      alignment: Alignment.center,
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          color: palette.terracottaAccent,
          backgroundColor: palette.peachContainer,
        ),
      ),
    );
  }
}

class _BotanicalFallback extends StatelessWidget {
  const _BotanicalFallback({
    required this.palette,
    required this.icon,
    this.width,
    this.height,
  });

  final GreenoraPalette palette;
  final IconData icon;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.peachContainer,
            AppColors.terracotta.withValues(alpha: 0.72),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: AppSpacing.iconXl,
        color: AppColors.white.withValues(alpha: 0.92),
      ),
    );
  }
}
