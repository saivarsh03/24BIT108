import 'package:material_ui/material_ui.dart';

import '../../../core/constants/garden_photos.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';

/// Community tab screen showcasing grower stories, swaps, and garden photos.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final Set<String> _likedPostIds = {};

  static const List<
      ({
        String id,
        String author,
        String topic,
        String body,
        int baseLikes,
        GardenPhoto photo,
      })> _posts = [
    (
      id: 'post_1',
      author: 'Maya Lin',
      topic: 'Planting',
      body:
          'Potted up a fresh batch of heirloom seedlings over the weekend—every single leaf perked up by morning light.',
      baseLikes: 24,
      photo: GardenPhotos.planting,
    ),
    (
      id: 'post_2',
      author: 'Arjun Patel',
      topic: 'Harvest',
      body:
          'Morning basket pull from our raised beds! Sweet red peppers and crisp greens straight to the kitchen table.',
      baseLikes: 41,
      photo: GardenPhotos.vegetables,
    ),
    (
      id: 'post_3',
      author: 'Clara Reyes',
      topic: 'Community',
      body:
          'Sharing rooted cuttings and compost tips this Sunday morning at the neighborhood garden plot.',
      baseLikes: 18,
      photo: GardenPhotos.community,
    ),
  ];

  void _toggleLike(String id) {
    setState(() {
      if (_likedPostIds.contains(id)) {
        _likedPostIds.remove(id);
      } else {
        _likedPostIds.add(id);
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
        title: Text('Community', style: theme.textTheme.headlineMedium),
      ),
      body: ListView.separated(
        key: const PageStorageKey<String>('community_scroll'),
        padding: AppSpacing.screenPadding,
        itemCount: _posts.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final post = _posts[index];
          final isLiked = _likedPostIds.contains(post.id);
          final likeCount = post.baseLikes + (isLiked ? 1 : 0);

          return Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GreenoraImage(
                  networkUrl: post.photo.networkUrl,
                  fallbackAsset: post.photo.assetPath,
                  fallbackIcon: post.photo.fallbackIcon,
                  height: 170,
                  width: double.infinity,
                  memCacheWidth: 720,
                  semanticLabel: post.photo.title,
                ),
                Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: palette.peachContainer,
                            child: Text(
                              post.author[0],
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: palette.terracottaAccent,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              post.author,
                              style: theme.textTheme.titleMedium,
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
                              post.topic,
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(post.body, style: theme.textTheme.bodyLarge),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () => _toggleLike(post.id),
                            icon: Icon(
                              isLiked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                            ),
                            label: Text('$likeCount'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          TextButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.chat_bubble_outline_rounded),
                            label: const Text('Reply'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
