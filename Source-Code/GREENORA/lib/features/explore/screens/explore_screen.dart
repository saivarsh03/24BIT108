import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../models/garden.dart';
import '../../../providers/gardens_provider.dart';
import '../widgets/garden_card.dart';

/// Explore Gardens directory with search, category filters, sorting,
/// favorites syncing, and navigation to full garden details.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  GardenSortOption _sortOption = GardenSortOption.recommended;

  static const List<String> _filters = [
    'All',
    'Favorites',
    'Organic',
    'Flowers',
    'Vegetables',
    'Community',
    'Composting',
    'Rooftop',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedCategory = 'All';
      _sortOption = GardenSortOption.recommended;
    });
  }

  Future<void> _openSortSheet() async {
    final chosen = await showModalBottomSheet<GardenSortOption>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final theme = Theme.of(context);
        final palette = theme.extension<GreenoraPalette>()!;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sort gardens', style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.md),
                for (final option in GardenSortOption.values)
                  ListTile(
                    leading: Icon(
                      _iconForSort(option),
                      color: option == _sortOption
                          ? palette.terracottaAccent
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    title: Text(option.label),
                    trailing: option == _sortOption
                        ? Icon(
                            Icons.check_rounded,
                            color: palette.terracottaAccent,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(option),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null && mounted) {
      setState(() => _sortOption = chosen);
    }
  }

  IconData _iconForSort(GardenSortOption option) {
    return switch (option) {
      GardenSortOption.recommended => Icons.auto_awesome_outlined,
      GardenSortOption.mostMembers => Icons.groups_outlined,
      GardenSortOption.highestRated => Icons.star_outline_rounded,
      GardenSortOption.nearest => Icons.near_me_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final gardens = ref.watch(gardensProvider);
    final favoriteIds = ref.watch(favoriteGardenIdsProvider);
    final joinedIds = ref.watch(joinedGardenIdsProvider);
    final query = _searchController.text.trim().toLowerCase();

    final filtered = gardens.where((garden) {
      final matchesCategory = switch (_selectedCategory) {
        'All' => true,
        'Favorites' => favoriteIds.contains(garden.id),
        final cat => garden.category.label == cat,
      };
      final matchesQuery = query.isEmpty ||
          garden.name.toLowerCase().contains(query) ||
          garden.location.toLowerCase().contains(query) ||
          garden.description.toLowerCase().contains(query) ||
          garden.category.label.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    int effectiveMembers(Garden g) =>
        g.memberCount + (joinedIds.contains(g.id) ? 1 : 0);

    switch (_sortOption) {
      case GardenSortOption.recommended:
        break;
      case GardenSortOption.mostMembers:
        filtered.sort(
          (a, b) => effectiveMembers(b).compareTo(effectiveMembers(a)),
        );
      case GardenSortOption.highestRated:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
      case GardenSortOption.nearest:
        filtered.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('Explore Gardens', style: theme.textTheme.headlineMedium),
        actions: [
          IconButton(
            tooltip: 'Open garden map',
            onPressed: () => context.push(AppRoutes.gardensMap),
            icon: const Icon(Icons.map_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: TextButton.icon(
              onPressed: _openSortSheet,
              icon: const Icon(Icons.sort_rounded, size: 20),
              label: const Text('Sort'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: ListView(
            key: const PageStorageKey<String>('explore_scroll'),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              // Search bar
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search by name, area, or garden style',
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

              // Category filter strip
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in _filters) ...[
                      FilterChip(
                        avatar: filter == 'Favorites'
                            ? Icon(
                                Icons.favorite_rounded,
                                size: 16,
                                color: _selectedCategory == filter
                                    ? theme.colorScheme.onPrimary
                                    : palette.terracottaAccent,
                              )
                            : null,
                        label: Text(
                          filter == 'Favorites' && favoriteIds.isNotEmpty
                              ? 'Favorites (${favoriteIds.length})'
                              : filter,
                        ),
                        selected: _selectedCategory == filter,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = filter),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Count & active sort header
              Row(
                children: [
                  Text(
                    '${filtered.length} ${filtered.length == 1 ? 'garden' : 'gardens'}',
                    style: theme.textTheme.titleMedium,
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: _openSortSheet,
                    borderRadius: AppSpacing.chipRadius,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: palette.plumContainer,
                        borderRadius: AppSpacing.chipRadius,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _iconForSort(_sortOption),
                            size: 14,
                            color: theme.colorScheme.tertiary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            _sortOption.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Empty state or responsive garden cards
              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Column(
                      children: [
                        Icon(
                          _selectedCategory == 'Favorites'
                              ? Icons.favorite_border_rounded
                              : Icons.search_off_rounded,
                          size: AppSpacing.huge,
                          color: palette.terracottaAccent,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _selectedCategory == 'Favorites'
                              ? 'No favorite gardens yet'
                              : 'No matching gardens',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _selectedCategory == 'Favorites'
                              ? 'Tap the heart on any garden card to save it here.'
                              : 'Try broadening your search or resetting your filters.',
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
                          for (final garden in filtered)
                            SizedBox(
                              width: cardWidth,
                              child: GardenCard(
                                garden: garden,
                                memberCount: effectiveMembers(garden),
                                isFavorite: favoriteIds.contains(garden.id),
                                onToggleFavorite: () => ref
                                    .read(favoriteGardenIdsProvider.notifier)
                                    .toggle(garden.id),
                                onTap: () => context.push(
                                  AppRoutes.gardenDetailPath(garden.id),
                                ),
                              ),
                            ),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        for (var i = 0; i < filtered.length; i++) ...[
                          GardenCard(
                            garden: filtered[i],
                            memberCount: effectiveMembers(filtered[i]),
                            isFavorite: favoriteIds.contains(filtered[i].id),
                            onToggleFavorite: () => ref
                                .read(favoriteGardenIdsProvider.notifier)
                                .toggle(filtered[i].id),
                            onTap: () => context.push(
                              AppRoutes.gardenDetailPath(filtered[i].id),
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
