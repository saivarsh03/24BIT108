import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Data model for a featured community or botanical garden.
class FeaturedGarden {
  const FeaturedGarden({
    required this.id,
    required this.title,
    required this.location,
    required this.tag,
    required this.rating,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String title;
  final String location;
  final String tag;
  final double rating;
  final IconData icon;
  final Color accentColor;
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
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: gardens.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final garden = gardens[index];
              return SizedBox(
                width: 248,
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
            Container(
              height: 112,
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    garden.accentColor.withValues(alpha: 0.85),
                    AppColors.darkCocoa.withValues(alpha: 0.82),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: Container(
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
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.darkCocoa.withValues(alpha: 0.55),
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
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Icon(
                      garden.icon,
                      size: 40,
                      color: AppColors.white.withValues(alpha: 0.42),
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
