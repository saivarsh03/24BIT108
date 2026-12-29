import 'package:material_ui/material_ui.dart';

import '../../../core/constants/garden_photos.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';

/// Learn tab screen with illustrated botanical care guides and bookmarking.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final Set<String> _bookmarkedIds = {};

  static const List<
      ({
        String id,
        String title,
        String duration,
        String summary,
        GardenPhoto photo,
      })> _guides = [
    (
      id: 'guide_water',
      title: 'Watering Without Guesswork',
      duration: '4 min read',
      summary: 'Read soil texture, seasonal shifts, and terracotta drying cues.',
      photo: GardenPhotos.watering,
    ),
    (
      id: 'guide_compost',
      title: 'Home Composting Basics',
      duration: '6 min read',
      summary: 'Layer leaves, greens, and aeration for rich garden humus.',
      photo: GardenPhotos.composting,
    ),
    (
      id: 'guide_flowers',
      title: 'Sunlit Pollinator Borders',
      duration: '5 min read',
      summary: 'Pair lavender and perennials that thrive in warm light.',
      photo: GardenPhotos.flowers,
    ),
    (
      id: 'guide_organic',
      title: 'Starting Raised Organic Beds',
      duration: '7 min read',
      summary: 'Plan companion crops, wooden frames, and easy irrigation.',
      photo: GardenPhotos.organicGarden,
    ),
  ];

  void _toggleBookmark(String id) {
    setState(() {
      if (_bookmarkedIds.contains(id)) {
        _bookmarkedIds.remove(id);
      } else {
        _bookmarkedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('Learn', style: theme.textTheme.headlineMedium),
      ),
      body: ListView(
        key: const PageStorageKey<String>('learn_scroll'),
        padding: AppSpacing.screenPadding,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: palette.plumContainer,
              borderRadius: AppSpacing.cardRadius,
              border: Border.all(color: palette.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Care Library', style: theme.textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${_bookmarkedIds.length} guide(s) bookmarked for quick reading.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.auto_stories_outlined,
                  size: AppSpacing.iconXl,
                  color: theme.colorScheme.tertiary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final guide in _guides) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GreenoraImage(
                      networkUrl: guide.photo.networkUrl,
                      fallbackAsset: guide.photo.assetPath,
                      fallbackIcon: guide.photo.fallbackIcon,
                      width: 76,
                      height: 84,
                      memCacheWidth: 260,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      semanticLabel: guide.title,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(guide.title, style: theme.textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            guide.duration,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: palette.terracottaAccent,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            guide.summary,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: _bookmarkedIds.contains(guide.id)
                          ? 'Remove bookmark'
                          : 'Bookmark guide',
                      onPressed: () => _toggleBookmark(guide.id),
                      icon: Icon(
                        _bookmarkedIds.contains(guide.id)
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: _bookmarkedIds.contains(guide.id)
                            ? palette.terracottaAccent
                            : null,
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
