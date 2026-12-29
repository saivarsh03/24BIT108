import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';
import '../../../models/garden.dart';
import '../../../providers/gardens_provider.dart';
import '../widgets/garden_detail_sections.dart';
import '../widgets/garden_gallery_section.dart';
import '../widgets/garden_map_preview.dart';

/// Detailed view for a garden including cover photo, gallery, description,
/// address, interactive map preview & directions, facilities, activities,
/// members list, favorite toggle, and join/leave functionality.
class GardenDetailScreen extends ConsumerWidget {
  const GardenDetailScreen({
    super.key,
    required this.gardenId,
  });

  final String gardenId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final gardens = ref.watch(gardensProvider);

    Garden? garden;
    for (final item in gardens) {
      if (item.id == gardenId) {
        garden = item;
        break;
      }
    }

    if (garden == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Garden Details')),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.yard_outlined,
                  size: AppSpacing.huge,
                  color: palette.terracottaAccent,
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Garden not found', style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Back to Explore'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final current = garden;
    final isFavorite = ref.watch(favoriteGardenIdsProvider).contains(current.id);
    final isJoined = ref.watch(joinedGardenIdsProvider).contains(current.id);
    final memberCount = current.memberCount + (isJoined ? 1 : 0);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            leading: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Material(
                color: AppColors.white.withValues(alpha: 0.92),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: () => context.pop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.darkCocoa,
                  ),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Material(
                  color: AppColors.white.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: isFavorite
                        ? 'Remove from favorites'
                        : 'Save to favorites',
                    onPressed: () => ref
                        .read(favoriteGardenIdsProvider.notifier)
                        .toggle(current.id),
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFavorite
                          ? AppColors.terracotta
                          : AppColors.darkCocoa,
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'garden_photo_${current.id}',
                    child: GreenoraImage(
                      networkUrl: current.photo.networkUrl,
                      fallbackAsset: current.photo.assetPath,
                      fallbackIcon: current.photo.fallbackIcon,
                      memCacheWidth: 960,
                      semanticLabel: current.name,
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.darkCocoa.withValues(alpha: 0.22),
                          AppColors.darkCocoa.withValues(alpha: 0.56),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.huge,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          Chip(label: Text(current.category.label)),
                          Chip(
                            backgroundColor: current.isOpenToday
                                ? palette.plumContainer
                                : palette.creamSurface,
                            label: Text(
                              current.isOpenToday
                                  ? 'Open today'
                                  : 'Closed today',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(current.name, style: theme.textTheme.displaySmall),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: palette.terracottaAccent,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              current.address,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Summary metrics
                      Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              icon: Icons.groups_outlined,
                              value: '$memberCount',
                              label: 'Members',
                              palette: palette,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: _MetricCard(
                              icon: Icons.star_rounded,
                              value: current.rating.toStringAsFixed(1),
                              label: 'Rating',
                              palette: palette,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: _MetricCard(
                              icon: Icons.directions_walk_rounded,
                              value: '${current.distanceKm} km',
                              label: 'Distance',
                              palette: palette,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      // Description
                      Text(
                        'About this garden',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        current.description,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      // Gallery
                      Text('Photo Gallery', style: theme.textTheme.headlineSmall),
                      const SizedBox(height: AppSpacing.md),
                      GardenGallerySection(photos: current.galleryPhotos),
                      const SizedBox(height: AppSpacing.xxl),

                      // Facilities
                      Text('Facilities', style: theme.textTheme.headlineSmall),
                      const SizedBox(height: AppSpacing.md),
                      GardenFacilitiesSection(facilities: current.facilities),
                      const SizedBox(height: AppSpacing.xxl),

                      // Activities
                      Text('Activities', style: theme.textTheme.headlineSmall),
                      const SizedBox(height: AppSpacing.md),
                      GardenActivitiesSection(activities: current.activities),
                      const SizedBox(height: AppSpacing.xxl),

                      // Members
                      Text('Members', style: theme.textTheme.headlineSmall),
                      const SizedBox(height: AppSpacing.md),
                      GardenMembersSection(
                        members: current.members,
                        totalCount: memberCount,
                        isUserJoined: isJoined,
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      // Map preview & directions
                      Text(
                        'Location & Directions',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      GardenMapPreview(
                        gardenName: current.name,
                        address: current.address,
                        latitude: current.latitude,
                        longitude: current.longitude,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            border: Border(top: BorderSide(color: palette.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isJoined ? 'Active member' : 'Open to new growers',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isJoined
                            ? palette.success
                            : palette.terracottaAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '$memberCount members · ${current.meetingSchedule.split('·').first.trim()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              isJoined
                  ? OutlinedButton.icon(
                      onPressed: () {
                        ref
                            .read(joinedGardenIdsProvider.notifier)
                            .toggle(current.id);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text('You left ${current.name}.'),
                            ),
                          );
                      },
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Leave Garden'),
                    )
                  : ElevatedButton.icon(
                      onPressed: () {
                        ref
                            .read(joinedGardenIdsProvider.notifier)
                            .toggle(current.id);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text('Welcome to ${current.name}!'),
                            ),
                          );
                      },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Join Garden'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.palette,
  });

  final IconData icon;
  final String value;
  final String label;
  final GreenoraPalette palette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        child: Column(
          children: [
            Icon(icon, color: palette.terracottaAccent, size: 22),
            const SizedBox(height: AppSpacing.xs),
            Text(value, style: theme.textTheme.titleMedium),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
