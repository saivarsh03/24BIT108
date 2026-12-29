import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Community tab screen showcasing grower stories, swaps, and plant tips.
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
      })> _posts = [
    (
      id: 'post_1',
      author: 'Maya Lin',
      topic: 'Shelfie',
      body:
          'Swapped my plastic nursery pots for breathable terracotta last weekend and my pothos already pushed out two fresh leaves.',
      baseLikes: 24,
    ),
    (
      id: 'post_2',
      author: 'Arjun Patel',
      topic: 'Tip',
      body:
          'Quick watering check: insert a wooden skewer two inches deep. If it comes out dry and clean, your plant is ready for a drink.',
      baseLikes: 41,
    ),
    (
      id: 'post_3',
      author: 'Clara Reyes',
      topic: 'Swap',
      body:
          'Sharing three rooted spider plant pups this Sunday morning near the Eastside botanical market!',
      baseLikes: 18,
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
            child: Padding(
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
          );
        },
      ),
    );
  }
}
