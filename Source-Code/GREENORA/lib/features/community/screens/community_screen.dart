import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../models/community_post.dart';
import '../../../providers/community_provider.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/community_post_card.dart';

/// Social-style Community Feed with gardening posts, pinned announcements,
/// profile photos, dates, post imagery, interactive likes, comments, and composer.
class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  String _selectedFilter = 'All';

  static const List<String> _filters = [
    'All',
    'Posts',
    'Announcements',
    'Planting',
    'Harvest',
    'Tips',
  ];

  Future<void> _openCreatePost() async {
    final published = await context.push<bool>(AppRoutes.createPost);
    if (published == true && mounted) {
      setState(() => _selectedFilter = 'All');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final posts = ref.watch(communityFeedProvider);

    final filtered = posts.where((post) {
      return switch (_selectedFilter) {
        'All' => true,
        'Posts' => post.type == CommunityPostType.post,
        'Announcements' => post.type == CommunityPostType.announcement,
        final topic => post.topic == topic,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('Community', style: theme.textTheme.headlineMedium),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: TextButton.icon(
              onPressed: _openCreatePost,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('New Post'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              // Filter bar
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    return FilterChip(
                      label: Text(filter),
                      selected: _selectedFilter == filter,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = filter),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xs),

              // Feed list
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: AppSpacing.screenPadding,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.forum_outlined,
                                size: AppSpacing.huge,
                                color: palette.terracottaAccent,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                'No posts in $_selectedFilter yet',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              OutlinedButton(
                                onPressed: () =>
                                    setState(() => _selectedFilter = 'All'),
                                child: const Text('Show All Posts'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        key: const PageStorageKey<String>('community_scroll'),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.sm,
                          AppSpacing.lg,
                          AppSpacing.xxl,
                        ),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.lg),
                        itemBuilder: (context, index) {
                          final post = filtered[index];
                          return CommunityPostCard(
                            post: post,
                            onToggleLike: () => ref
                                .read(communityFeedProvider.notifier)
                                .toggleLike(post.id),
                            onOpenComments: () =>
                                showCommentsSheet(context, post.id),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
