import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';
import '../../../models/learning_topic.dart';

/// Rounded card representing a guide/lesson with live progress indicator.
class LearningTopicCard extends StatelessWidget {
  const LearningTopicCard({
    super.key,
    required this.topic,
    required this.isBookmarked,
    required this.isCompleted,
    required this.progress,
    required this.onToggleBookmark,
    required this.onTap,
  });

  final LearningTopic topic;
  final bool isBookmarked;
  final bool isCompleted;
  final double progress;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final percent = (progress * 100).round();

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 146,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'learning_photo_${topic.id}',
                    child: GreenoraImage(
                      networkUrl: topic.photo.networkUrl,
                      fallbackAsset: topic.photo.assetPath,
                      fallbackIcon: topic.photo.fallbackIcon,
                      memCacheWidth: 680,
                      semanticLabel: topic.title,
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.darkCocoa.withValues(alpha: 0.28),
                          AppColors.darkCocoa.withValues(alpha: 0.04),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.md,
                    left: AppSpacing.md,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.94),
                        borderRadius: AppSpacing.chipRadius,
                      ),
                      child: Text(
                        topic.category.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.darkCocoa,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: Material(
                      color: AppColors.white.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: isBookmarked
                            ? 'Remove bookmark'
                            : 'Bookmark guide',
                        constraints: const BoxConstraints.tightFor(
                          width: 40,
                          height: 40,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: onToggleBookmark,
                        icon: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 20,
                          color: isBookmarked
                              ? AppColors.terracotta
                              : AppColors.darkCocoa,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${topic.readMinutes} min read',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.terracottaAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text('·', style: theme.textTheme.bodySmall),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        topic.difficulty.label,
                        style: theme.textTheme.labelSmall,
                      ),
                      if (isCompleted) ...[
                        const Spacer(),
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: palette.success,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    topic.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    topic.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: AppSpacing.chipRadius,
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: palette.peachContainer,
                            color: isCompleted
                                ? palette.success
                                : theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '$percent%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isCompleted
                              ? palette.success
                              : palette.terracottaAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Text(
                        isCompleted
                            ? 'Read again'
                            : percent > 0
                                ? 'Continue lesson'
                                : 'Start lesson',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: palette.terracottaAccent,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: palette.terracottaAccent,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
