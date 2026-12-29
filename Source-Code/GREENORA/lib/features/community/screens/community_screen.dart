import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/garden_photos.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';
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

  void _openNewPostSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _NewPostSheet(),
    );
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
              onPressed: _openNewPostSheet,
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

class _NewPostSheet extends ConsumerStatefulWidget {
  const _NewPostSheet();

  @override
  ConsumerState<_NewPostSheet> createState() => _NewPostSheetState();
}

class _NewPostSheetState extends ConsumerState<_NewPostSheet> {
  final TextEditingController _bodyController = TextEditingController();
  String _selectedTopic = 'Planting';
  GardenPhoto? _selectedPhoto = GardenPhotos.planting;

  static const List<String> _topics = ['Planting', 'Harvest', 'Tips'];

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  void _publish() {
    final text = _bodyController.text.trim();
    if (text.isEmpty) return;

    ref.read(communityFeedProvider.notifier).addPost(
          body: text,
          topic: _selectedTopic,
          photo: _selectedPhoto,
        );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Your post was shared with the community!')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text('Share an update', style: theme.textTheme.headlineSmall),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close composer',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final topic in _topics)
                    ChoiceChip(
                      label: Text(topic),
                      selected: _selectedTopic == topic,
                      onSelected: (_) => setState(() => _selectedTopic = topic),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _bodyController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Share a harvest, tip, or garden moment...',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Attach photo', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: GardenPhotos.all.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final photo = GardenPhotos.all[index];
                    final isSelected = _selectedPhoto?.id == photo.id;
                    return GestureDetector(
                      onTap: () => setState(
                        () => _selectedPhoto = isSelected ? null : photo,
                      ),
                      child: Container(
                        width: 64,
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.terracotta
                                : palette.border,
                            width: isSelected ? 2.5 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: GreenoraImage(
                          networkUrl: photo.networkUrl,
                          fallbackAsset: photo.assetPath,
                          fallbackIcon: photo.fallbackIcon,
                          memCacheWidth: 160,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: _publish,
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Publish Post'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
