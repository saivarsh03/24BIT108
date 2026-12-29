import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';
import '../../../providers/community_provider.dart';
import '../../../providers/gardens_provider.dart';
import '../../../providers/learning_provider.dart';

/// Unified search screen querying gardens, learning topics, and community posts.
class UnifiedSearchScreen extends ConsumerStatefulWidget {
  const UnifiedSearchScreen({super.key});

  @override
  ConsumerState<UnifiedSearchScreen> createState() =>
      _UnifiedSearchScreenState();
}

class _UnifiedSearchScreenState extends ConsumerState<UnifiedSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _selectedScope = 'All';

  static const List<String> _scopes = [
    'All',
    'Gardens',
    'Learning',
    'Posts',
  ];

  static const List<String> _suggestions = [
    'Compost',
    'Lavender',
    'Watering',
    'Terracotta',
    'Harvest',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applySuggestion(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: term.length),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final query = _controller.text.trim().toLowerCase();

    final gardens = ref.watch(gardensProvider).where((g) {
      if (_selectedScope != 'All' && _selectedScope != 'Gardens') return false;
      if (query.isEmpty) return false;
      return g.name.toLowerCase().contains(query) ||
          g.location.toLowerCase().contains(query) ||
          g.description.toLowerCase().contains(query) ||
          g.category.label.toLowerCase().contains(query);
    }).toList();

    final topics = ref.watch(learningTopicsProvider).where((t) {
      if (_selectedScope != 'All' && _selectedScope != 'Learning') return false;
      if (query.isEmpty) return false;
      return t.title.toLowerCase().contains(query) ||
          t.summary.toLowerCase().contains(query) ||
          t.category.label.toLowerCase().contains(query);
    }).toList();

    final posts = ref.watch(communityFeedProvider).where((p) {
      if (_selectedScope != 'All' && _selectedScope != 'Posts') return false;
      if (query.isEmpty) return false;
      return (p.title?.toLowerCase().contains(query) ?? false) ||
          p.body.toLowerCase().contains(query) ||
          p.authorName.toLowerCase().contains(query) ||
          p.topic.toLowerCase().contains(query);
    }).toList();

    final totalResults = gardens.length + topics.length + posts.length;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('Search GREENORA', style: theme.textTheme.headlineSmall),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              TextField(
                controller: _controller,
                autofocus: false,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search gardens, guides, or community posts',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _controller.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Scope filters
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final scope in _scopes) ...[
                      FilterChip(
                        label: Text(scope),
                        selected: _selectedScope == scope,
                        onSelected: (_) =>
                            setState(() => _selectedScope = scope),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Empty query -> helpful suggestions
              if (query.isEmpty) ...[
                Text(
                  'Try searching for',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final term in _suggestions)
                      ActionChip(
                        avatar: Icon(
                          Icons.search_rounded,
                          size: 16,
                          color: palette.terracottaAccent,
                        ),
                        label: Text(term),
                        onPressed: () => _applySuggestion(term),
                      ),
                  ],
                ),
              ] else if (totalResults == 0) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: AppSpacing.huge,
                          color: palette.terracottaAccent,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'No results for "${_controller.text.trim()}"',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Try another keyword or switch scope back to All.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Text(
                  '$totalResults ${totalResults == 1 ? 'result' : 'results'}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                if (gardens.isNotEmpty) ...[
                  Text(
                    'Gardens (${gardens.length})',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final garden in gardens) ...[
                    Card(
                      child: ListTile(
                        leading: GreenoraImage(
                          networkUrl: garden.photo.networkUrl,
                          fallbackAsset: garden.photo.assetPath,
                          width: 48,
                          height: 48,
                          memCacheWidth: 160,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        title: Text(garden.name),
                        subtitle: Text(
                          '${garden.category.label} · ${garden.location}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(
                          AppRoutes.gardenDetailPath(garden.id),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                ],

                if (topics.isNotEmpty) ...[
                  Text(
                    'Learning Topics (${topics.length})',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final topic in topics) ...[
                    Card(
                      child: ListTile(
                        leading: GreenoraImage(
                          networkUrl: topic.photo.networkUrl,
                          fallbackAsset: topic.photo.assetPath,
                          width: 48,
                          height: 48,
                          memCacheWidth: 160,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        title: Text(topic.title),
                        subtitle: Text(
                          '${topic.category.label} · ${topic.readMinutes} min read',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(
                          AppRoutes.topicDetailPath(topic.id),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                ],

                if (posts.isNotEmpty) ...[
                  Text(
                    'Community Posts (${posts.length})',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final post in posts) ...[
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: palette.plumContainer,
                          child: Icon(
                            Icons.forum_outlined,
                            size: 20,
                            color: theme.colorScheme.tertiary,
                          ),
                        ),
                        title: Text(
                          post.title ?? post.authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${post.authorName} · ${post.body}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.go(AppRoutes.community),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
