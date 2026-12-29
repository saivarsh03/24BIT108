import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Learn tab screen with curated botanical guides and bookmarking.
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
        IconData icon,
      })> _guides = [
    (
      id: 'guide_water',
      title: 'Watering Without Guesswork',
      duration: '4 min read',
      summary: 'Read soil texture, seasonal shifts, and terracotta drying cues.',
      icon: Icons.water_drop_outlined,
    ),
    (
      id: 'guide_light',
      title: 'Mapping Your Home Light',
      duration: '6 min read',
      summary: 'Match bright, medium, and low-light corners to thriving foliage.',
      icon: Icons.wb_sunny_outlined,
    ),
    (
      id: 'guide_soil',
      title: 'Building Airy Soil Mixes',
      duration: '5 min read',
      summary: 'Balance bark, perlite, and compost for resilient root systems.',
      icon: Icons.layers_outlined,
    ),
    (
      id: 'guide_prop',
      title: 'Gentle Node Propagation',
      duration: '7 min read',
      summary: 'Multiply trailing vines in water jars and transition safely.',
      icon: Icons.content_cut_outlined,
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
                padding: AppSpacing.cardPadding,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: palette.peachContainer,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Icon(guide.icon, color: palette.terracottaAccent),
                    ),
                    const SizedBox(width: AppSpacing.lg),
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
