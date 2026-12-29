import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../providers/progress_provider.dart';

/// Interactive gardening tasks checklist card.
class GardeningTasksCard extends StatelessWidget {
  const GardeningTasksCard({
    super.key,
    required this.tasks,
    required this.completedIds,
    required this.onToggle,
  });

  final List<GardeningTask> tasks;
  final Set<String> completedIds;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Card(
      child: Column(
        children: [
          for (var i = 0; i < tasks.length; i++) ...[
            Builder(
              builder: (context) {
                final task = tasks[i];
                final isDone = completedIds.contains(task.id);
                return CheckboxListTile(
                  value: isDone,
                  activeColor: palette.success,
                  onChanged: (_) => onToggle(task.id),
                  secondary: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isDone
                          ? palette.success.withValues(alpha: 0.16)
                          : palette.peachContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Icon(
                      task.icon,
                      size: 18,
                      color: isDone
                          ? palette.success
                          : palette.terracottaAccent,
                    ),
                  ),
                  title: Text(
                    task.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      decoration: isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text(
                    '${task.dueLabel} · ${task.subtitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                );
              },
            ),
            if (i != tasks.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }
}

/// Responsive achievements showcase grid.
class AchievementsSection extends StatelessWidget {
  const AchievementsSection({
    super.key,
    required this.achievements,
  });

  final List<ProgressAchievement> achievements;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 700 ? 3 : 2;
        const spacing = AppSpacing.md;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final ach in achievements)
              SizedBox(
                width: width,
                child: Card(
                  color: ach.isUnlocked
                      ? palette.peachContainer
                      : theme.cardTheme.color,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppSpacing.cardRadius,
                    side: BorderSide(
                      color: ach.isUnlocked
                          ? AppColors.terracotta
                          : palette.border,
                      width: ach.isUnlocked ? 1.3 : 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CircleAvatar(
                              radius: 19,
                              backgroundColor: ach.isUnlocked
                                  ? AppColors.terracotta
                                  : palette.creamSurface,
                              child: Icon(
                                ach.icon,
                                size: 19,
                                color: ach.isUnlocked
                                    ? AppColors.white
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (ach.isUnlocked)
                              Icon(
                                Icons.verified_rounded,
                                size: 18,
                                color: palette.terracottaAccent,
                              )
                            else
                              Text(
                                ach.progressText,
                                style: theme.textTheme.labelSmall,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          ach.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          ach.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ClipRRect(
                          borderRadius: AppSpacing.chipRadius,
                          child: LinearProgressIndicator(
                            value: ach.progressRatio,
                            minHeight: 5,
                            backgroundColor:
                                AppColors.white.withValues(alpha: 0.65),
                            color: ach.isUnlocked
                                ? palette.terracottaAccent
                                : theme.colorScheme.tertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
