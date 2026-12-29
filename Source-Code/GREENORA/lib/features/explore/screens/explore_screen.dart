import 'package:material_ui/material_ui.dart';

import '../../../core/constants/garden_photos.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';

/// Explore tab screen showcasing curated gardening photography, search, and filters.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _activeFilter = 'All';

  static const List<String> _filters = [
    'All',
    'Indoor',
    'Low Light',
    'Pet Safe',
    'Planters',
    'Outdoor',
  ];

  static const List<
      ({String name, String tag, String meta, GardenPhoto photo})>
      _collections = [
    (
      name: 'Snake Plant Laurentii',
      tag: 'Low Light',
      meta: 'Air purifying · Very easy',
      photo: GardenPhotos.planting,
    ),
    (
      name: 'Parlor Palm',
      tag: 'Pet Safe',
      meta: 'Shaded corners · Gentle fronds',
      photo: GardenPhotos.organicGarden,
    ),
    (
      name: 'Clay Pedestal Pot',
      tag: 'Planters',
      meta: 'Terracotta · Drainage tray',
      photo: GardenPhotos.watering,
    ),
    (
      name: 'Monstera Deliciosa',
      tag: 'Indoor',
      meta: 'Bright indirect · Statement leaf',
      photo: GardenPhotos.flowers,
    ),
    (
      name: 'Rosemary Herb Trio',
      tag: 'Outdoor',
      meta: 'Full sun · Balcony friendly',
      photo: GardenPhotos.vegetables,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final query = _searchController.text.trim().toLowerCase();

    final visible = _collections.where((item) {
      final matchesFilter =
          _activeFilter == 'All' || item.tag == _activeFilter;
      final matchesQuery = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.meta.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('Explore', style: theme.textTheme.headlineMedium),
      ),
      body: ListView(
        key: const PageStorageKey<String>('explore_scroll'),
        padding: AppSpacing.screenPadding,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search plants, pots, or light needs',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (query.isEmpty) ...[
            Text('Garden Gallery', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 152,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: GardenPhotos.all.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.md),
                itemBuilder: (context, index) {
                  final photo = GardenPhotos.all[index];
                  return _GalleryStoryTile(photo: photo);
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final filter in _filters) ...[
                  FilterChip(
                    label: Text(filter),
                    selected: _activeFilter == filter,
                    onSelected: (_) => setState(() => _activeFilter = filter),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            '${visible.length} Curated Items',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          if (visible.isEmpty)
            Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: AppSpacing.iconXl,
                      color: palette.terracottaAccent,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'No matches found',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Try another keyword or reset your active filter.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            )
          else
            for (final item in visible) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      GreenoraImage(
                        networkUrl: item.photo.networkUrl,
                        fallbackAsset: item.photo.assetPath,
                        fallbackIcon: item.photo.fallbackIcon,
                        width: 68,
                        height: 68,
                        memCacheWidth: 220,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        semanticLabel: item.name,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: theme.textTheme.titleMedium),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(item.meta, style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: palette.plumContainer,
                          borderRadius: AppSpacing.chipRadius,
                        ),
                        child: Text(
                          item.tag,
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
        ],
      ),
    );
  }
}

class _GalleryStoryTile extends StatelessWidget {
  const _GalleryStoryTile({required this.photo});

  final GardenPhoto photo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: AppSpacing.cardRadius,
      child: SizedBox(
        width: 196,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GreenoraImage(
              networkUrl: photo.networkUrl,
              fallbackAsset: photo.assetPath,
              fallbackIcon: photo.fallbackIcon,
              memCacheWidth: 480,
              semanticLabel: photo.category,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.darkCocoa.withValues(alpha: 0.05),
                    AppColors.darkCocoa.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    photo.category,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                  Text(
                    photo.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.dustyPeach,
                    ),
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
