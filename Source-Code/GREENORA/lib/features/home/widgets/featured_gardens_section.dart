import 'package:material_ui/material_ui.dart';

import '../../../core/constants/garden_photos.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';

/// Data model for a featured community or botanical garden.
class FeaturedGarden {
  const FeaturedGarden({
    required this.id,
    required this.title,
    required this.location,
    required this.tag,
    required this.rating,
    required this.photo,
  });

  final String id;
  final String title;
  final String location;
  final String tag;
  final double rating;
  final GardenPhoto photo;
}

/// Horizontally scrollable featured gardens showcase (grid on wide screens).
class FeaturedGardensSection extends StatelessWidget {
  const FeaturedGardensSection({
    super.key,
    required this.gardens,
    required this.onGardenTap,
  });

  final List<FeaturedGarden> gardens;
  final ValueChanged<FeaturedGarden> onGardenTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 700) {
          final columns = constraints.maxWidth >= 980 ? 3 : 2;
          const spacing = AppSpacing.md;
          final width =
              (constraints.maxWidth - spacing * (columns - 1)) / columns;

          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final garden in gardens)
                SizedBox(
                  width: width,
                  child: _GardenCard(
                    garden: garden,
                    onTap: () => onGardenTap(garden),
                  ),
                ),
            ],
          );
        }

        return SizedBox(
          height: 224,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: gardens.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final garden = gardens[index];
              return SizedBox(
                width: 256,
                child: _GardenCard(
                  garden: garden,
                  onTap: () => onGardenTap(garden),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _GardenCard extends StatelessWidget {
  const _GardenCard({
    required this.garden,
    required this.onTap,
  });

  final FeaturedGarden garden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 128,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GreenoraImage(
                    networkUrl: garden.photo.networkUrl,
                    fallbackAsset: garden.photo.assetPath,
                    fallbackIcon: garden.photo.fallbackIcon,
                    memCacheWidth: 640,
                    semanticLabel: garden.photo.title,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.darkCocoa.withValues(alpha: 0.25),
                          AppColors.darkCocoa.withValues(alpha: 0.08),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.92),
                            borderRadius: AppSpacing.chipRadius,
                          ),
                          child: Text(
                            garden.tag,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.darkCocoa,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.darkCocoa.withValues(alpha: 0.65),
                            borderRadius: AppSpacing.chipRadius,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: AppColors.dustyPeach,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                garden.rating.toStringAsFixed(1),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    garden.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: palette.terracottaAccent,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          garden.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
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
