import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';
import '../../../models/learning_topic.dart';
import '../../../providers/learning_provider.dart';
import '../widgets/learning_topic_card.dart';

/// Learning Hub featuring all 6 core gardening categories, live search,
/// curated learning cards, bookmarking, progress percentages, and topic details.
class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedFilter = 'All';
    });
  }

  double _categoryProgress(
    LearningCategory category,
    List<LearningTopic> allTopics,
    Set<String> completedIds,
    Map<String, Set<int>> completedSteps,
  ) {
    final matching = allTopics.where((t) => t.category == category).toList();
    if (matching.isEmpty) return 0.0;
    final sum = matching.fold<double>(
      0.0,
      (acc, t) => acc + computeTopicProgress(t, completedIds, completedSteps),
    );
    return (sum / matching.length).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final topics = ref.watch(learningTopicsProvider);
    final bookmarkedIds = ref.watch(bookmarkedTopicIdsProvider);
    final completedIds = ref.watch(completedTopicIdsProvider);
    final completedSteps = ref.watch(completedStepsProvider);
    final query = _searchController.text.trim().toLowerCase();

    final progress = topics.isEmpty ? 0.0 : completedIds.length / topics.length;
    final overallPercent = (progress * 100).round();

    final filtered = topics.where((topic) {
      final matchesFilter = switch (_selectedFilter) {
        'All' => true,
        'Bookmarked' => bookmarkedIds.contains(topic.id),
        final cat => topic.category.label == cat,
      };
      final matchesQuery = query.isEmpty ||
          topic.title.toLowerCase().contains(query) ||
          topic.summary.toLowerCase().contains(query) ||
          topic.category.label.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('Learn', style: theme.textTheme.headlineMedium),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: ListView(
            key: const PageStorageKey<String>('learn_scroll'),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              // Overall Care Library Progress Banner with percentage ring
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: palette.plumContainer,
                  borderRadius: AppSpacing.cardRadius,
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Care Library',
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                '${bookmarkedIds.length} guide(s) bookmarked for quick reading.',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        SizedBox(
                          width: 58,
                          height: 58,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 6,
                                backgroundColor:
                                    AppColors.white.withValues(alpha: 0.65),
                                color: overallPercent == 100
                                    ? palette.success
                                    : theme.colorScheme.primary,
                              ),
                              Center(
                                child: Text(
                                  '$overallPercent%',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: AppSpacing.chipRadius,
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: AppColors.white.withValues(alpha: 0.6),
                        color: overallPercent == 100
                            ? palette.success
                            : theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${completedIds.length} of ${topics.length} guides completed · $overallPercent%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Search bar
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search guides, composting, watering...',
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
              const SizedBox(height: AppSpacing.md),

              // Category filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _selectedFilter == 'All',
                      onSelected: (_) =>
                          setState(() => _selectedFilter = 'All'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      avatar: Icon(
                        Icons.bookmark_rounded,
                        size: 16,
                        color: _selectedFilter == 'Bookmarked'
                            ? theme.colorScheme.onPrimary
                            : palette.terracottaAccent,
                      ),
                      label: Text(
                        bookmarkedIds.isNotEmpty
                            ? 'Bookmarked (${bookmarkedIds.length})'
                            : 'Bookmarked',
                      ),
                      selected: _selectedFilter == 'Bookmarked',
                      onSelected: (_) =>
                          setState(() => _selectedFilter = 'Bookmarked'),
                    ),
                    for (final category in LearningCategory.values) ...[
                      const SizedBox(width: AppSpacing.sm),
                      FilterChip(
                        label: Text(category.label),
                        selected: _selectedFilter == category.label,
                        onSelected: (_) => setState(
                          () => _selectedFilter = category.label,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Visual 6-category browse cards with mini progress bars
              if (_selectedFilter == 'All' && query.isEmpty) ...[
                Text(
                  'Browse Categories',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 700 ? 3 : 2;
                    const spacing = AppSpacing.md;
                    final tileWidth =
                        (constraints.maxWidth - spacing * (columns - 1)) /
                            columns;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final category in LearningCategory.values)
                          SizedBox(
                            width: tileWidth,
                            child: _CategoryTile(
                              category: category,
                              progress: _categoryProgress(
                                category,
                                topics,
                                completedIds,
                                completedSteps,
                              ),
                              onTap: () => setState(
                                () => _selectedFilter = category.label,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],

              // Topic list header
              Row(
                children: [
                  Text(
                    _selectedFilter == 'All'
                        ? 'Featured Guides'
                        : _selectedFilter,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const Spacer(),
                  Text(
                    '${filtered.length} ${filtered.length == 1 ? 'guide' : 'guides'}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Column(
                      children: [
                        Icon(
                          _selectedFilter == 'Bookmarked'
                              ? Icons.bookmark_border_rounded
                              : Icons.search_off_rounded,
                          size: AppSpacing.huge,
                          color: palette.terracottaAccent,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _selectedFilter == 'Bookmarked'
                              ? 'No bookmarked guides yet'
                              : 'No matching guides found',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Try clearing your search or choosing another category.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        OutlinedButton(
                          onPressed: _resetFilters,
                          child: const Text('Reset Filters'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 700) {
                      const spacing = AppSpacing.lg;
                      final cardWidth = (constraints.maxWidth - spacing) / 2;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final topic in filtered)
                            SizedBox(
                              width: cardWidth,
                              child: LearningTopicCard(
                                topic: topic,
                                isBookmarked: bookmarkedIds.contains(topic.id),
                                isCompleted: completedIds.contains(topic.id),
                                progress: computeTopicProgress(
                                  topic,
                                  completedIds,
                                  completedSteps,
                                ),
                                onToggleBookmark: () => ref
                                    .read(bookmarkedTopicIdsProvider.notifier)
                                    .toggle(topic.id),
                                onTap: () => context.push(
                                  AppRoutes.topicDetailPath(topic.id),
                                ),
                              ),
                            ),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        for (var i = 0; i < filtered.length; i++) ...[
                          LearningTopicCard(
                            topic: filtered[i],
                            isBookmarked:
                                bookmarkedIds.contains(filtered[i].id),
                            isCompleted: completedIds.contains(filtered[i].id),
                            progress: computeTopicProgress(
                              filtered[i],
                              completedIds,
                              completedSteps,
                            ),
                            onToggleBookmark: () => ref
                                .read(bookmarkedTopicIdsProvider.notifier)
                                .toggle(filtered[i].id),
                            onTap: () => context.push(
                              AppRoutes.topicDetailPath(filtered[i].id),
                            ),
                          ),
                          if (i != filtered.length - 1)
                            const SizedBox(height: AppSpacing.lg),
                        ],
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.progress,
    required this.onTap,
  });

  final LearningCategory category;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (progress * 100).round();

    return Card(
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 124,
          child: Stack(
            fit: StackFit.expand,
            children: [
              GreenoraImage(
                networkUrl: category.photo.networkUrl,
                fallbackAsset: category.photo.assetPath,
                fallbackIcon: category.icon,
                memCacheWidth: 480,
                semanticLabel: category.label,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.darkCocoa.withValues(alpha: 0.25),
                      AppColors.darkCocoa.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkCocoa.withValues(alpha: 0.65),
                    borderRadius: AppSpacing.chipRadius,
                  ),
                  child: Text(
                    '$percent%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(
                      category.icon,
                      size: 18,
                      color: AppColors.dustyPeach,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      category.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ClipRRect(
                      borderRadius: AppSpacing.chipRadius,
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: AppColors.white.withValues(alpha: 0.3),
                        color: AppColors.dustyPeach,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
