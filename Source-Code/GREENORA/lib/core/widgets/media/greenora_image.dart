import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Reusable image wrapper supporting local assets with a styled botanical fallback.
class GreenoraImage extends StatelessWidget {
  const GreenoraImage({
    super.key,
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.fallbackIcon = Icons.eco_outlined,
  });

  final String assetPath;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<GreenoraPalette>()!;

    final image = Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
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
            fallbackIcon,
            size: AppSpacing.iconXl,
            color: AppColors.white.withValues(alpha: 0.9),
          ),
        );
      },
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}
