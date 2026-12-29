import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';

/// Editorial gardening hero card with warm scrim and primary CTA.
class GardeningHeroCard extends StatelessWidget {
  const GardeningHeroCard({
    super.key,
    required this.onExploreTap,
  });

  final VoidCallback onExploreTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: AppSpacing.cardRadius,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 224),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GreenoraImage(
                assetPath: AppAssets.homeHeroImage,
                fit: BoxFit.cover,
                fallbackIcon: Icons.yard_outlined,
              ),
            ),
            // Warm Dark Cocoa gradient scrim for high-contrast overlay copy
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.darkCocoa.withValues(alpha: 0.14),
                      AppColors.darkCocoa.withValues(alpha: 0.80),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xxl + AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.dustyPeach.withValues(alpha: 0.92),
                      borderRadius: AppSpacing.chipRadius,
                    ),
                    child: Text(
                      'Autumn Courtyard Edit',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.darkCocoa,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Grow calm spaces\nrooted in nature.',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.white,
                      height: 1.18,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton.icon(
                    onPressed: onExploreTap,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                    ),
                    icon: const Icon(Icons.explore_outlined, size: 18),
                    label: const Text('Explore Gardens'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
