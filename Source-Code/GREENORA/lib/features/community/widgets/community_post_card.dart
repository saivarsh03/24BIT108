import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';
import '../../../models/community_post.dart';

/// Formats a post or comment timestamp concisely for the social feed.
String formatCommunityDate(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return DateFormat('MMM d, y').format(dateTime);
}

/// Reusable circular avatar showing a profile photo with initials fallback.
class CommunityAvatar extends StatelessWidget {
  const CommunityAvatar({
    super.key,
    required this.name,
    required this.initials,
    this.photoNetworkUrl,
    this.photoAssetPath,
    this.radius = 22,
  });

  final String name;
  final String initials;
  final String? photoNetworkUrl;
  final String? photoAssetPath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final size = radius * 2;

    if (photoNetworkUrl != null || photoAssetPath != null) {
      return ClipOval(
        child: GreenoraImage(
          networkUrl: photoNetworkUrl,
          fallbackAsset: photoAssetPath,
          assetPath: photoAssetPath,
          width: size,
          height: size,
          memCacheWidth: (size * 3).round(),
          fallbackIcon: Icons.person_outline_rounded,
          semanticLabel: '$name profile photo',
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: palette.peachContainer,
      child: Text(
        initials,
        style: theme.textTheme.labelLarge?.copyWith(
          color: palette.terracottaAccent,
        ),
      ),
    );
  }
}

/// Social-style card for a gardening post or studio announcement.
class CommunityPostCard extends StatelessWidget {
  const CommunityPostCard({
    super.key,
    required this.post,
    required this.onToggleLike,
    required this.onOpenComments,
  });

  final CommunityPost post;
  final VoidCallback onToggleLike;
  final VoidCallback onOpenComments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final isAnnouncement = post.type == CommunityPostType.announcement;

    return Card(
      color: isAnnouncement ? palette.plumContainer : theme.cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.cardRadius,
        side: BorderSide(
          color: isAnnouncement ? theme.colorScheme.tertiary : palette.border,
          width: isAnnouncement ? 1.2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author header
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CommunityAvatar(
                  name: post.authorName,
                  initials: post.authorInitials,
                  photoNetworkUrl: post.avatarPhoto?.networkUrl,
                  photoAssetPath: post.avatarPhoto?.assetPath,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          if (post.isPinned) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Icon(
                              Icons.push_pin_rounded,
                              size: 14,
                              color: theme.colorScheme.tertiary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '${post.authorRole} · ${formatCommunityDate(post.createdAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: isAnnouncement
                        ? theme.colorScheme.tertiary
                        : palette.peachContainer,
                    borderRadius: AppSpacing.chipRadius,
                  ),
                  child: Text(
                    post.topic,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isAnnouncement
                          ? AppColors.white
                          : theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Post title & description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.title != null && post.title!.isNotEmpty) ...[
                  Text(
                    post.title!,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                Text(
                  post.body,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),

          // Device-selected or curated post photograph
          if (post.localImageBytes != null) ...[
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Image.memory(
                  post.localImageBytes!,
                  height: 204,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  semanticLabel: post.title ?? 'Gardening post photo',
                ),
              ),
            ),
          ] else if (post.photo != null) ...[
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: GreenoraImage(
                networkUrl: post.photo!.networkUrl,
                fallbackAsset: post.photo!.assetPath,
                fallbackIcon: post.photo!.fallbackIcon,
                height: 204,
                width: double.infinity,
                memCacheWidth: 800,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                semanticLabel: post.photo!.title,
              ),
            ),
          ],

          // Actions bar (likes & comments)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: 0,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: onToggleLike,
                  style: TextButton.styleFrom(
                    foregroundColor: post.isLiked
                        ? AppColors.terracotta
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      post.isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      key: ValueKey<bool>(post.isLiked),
                      size: 20,
                    ),
                  ),
                  label: Text('${post.likeCount}'),
                ),
                TextButton.icon(
                  onPressed: onOpenComments,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.onSurfaceVariant,
                  ),
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 19,
                  ),
                  label: Text(
                    '${post.comments.length} ${post.comments.length == 1 ? 'Comment' : 'Comments'}',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
