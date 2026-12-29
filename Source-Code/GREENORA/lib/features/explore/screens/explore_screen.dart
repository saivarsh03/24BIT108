import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Explore tab screen for discovering plants, planters, and local spaces.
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

  static const List<({String name, String tag, String meta, IconData icon})>
      _collections = [
    (
      name: 'Snake Plant Laurentii',
      tag: 'Low Light',
      meta: 'Air purifying · Very easy',
      icon: Icons.energy_savings_leaf_outlined,
    ),
    (
      name: 'Parlor Palm',
      tag: 'Pet Safe',
      meta: 'Shaded corners · Gentle fronds',
      icon: Icons.nature_outlined,
    ),
    (
      name: 'Clay Pedestal Pot',
      tag: 'Planters',
      meta: 'Terracotta · Drainage tray',
      icon: Icons.local_florist_outlined,
    ),
    (
      name: 'Monstera Deliciosa',
      tag: 'Indoor',
      meta: 'Bright indirect · Statement leaf',
      icon: Icons.eco_outlined,
    ),
    (
      name: 'Rosemary Herb Trio',
      tag: 'Outdoor',
      meta: 'Full sun · Balcony friendly',
      icon: Icons.grass_outlined,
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
          const SizedBox(height: AppSpacing.lg),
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
                  padding: AppSpacing.cardPadding,
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: palette.creamSurface,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                        child: Icon(
                          item.icon,
                          color: palette.terracottaAccent,
                          size: AppSpacing.iconLg,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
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
