import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../providers/events_provider.dart';
import '../../../providers/gardens_provider.dart';
import '../../../providers/learning_provider.dart';
import '../../../providers/progress_provider.dart';
import '../widgets/progress_charts.dart';
import '../widgets/progress_sections.dart';

/// My Progress dashboard uniting joined gardens, completed lessons,
/// registered events, interactive gardening tasks, charts, and achievements.
class MyProgressScreen extends ConsumerWidget {
  const MyProgressScreen({super.key});

  String _levelForProgress(double progress) {
    if (progress >= 0.85) return 'Master';
    if (progress >= 0.55) return 'Cultivator';
    if (progress >= 0.25) return 'Sprout';
    return 'Seedling';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    final joinedGardens = ref.watch(joinedGardenIdsProvider).length;
    final totalGardens = ref.watch(gardensProvider).length;

    final completedLessons = ref.watch(completedTopicIdsProvider).length;
    final totalLessons = ref.watch(learningTopicsProvider).length;

    final registeredEvents = ref.watch(rsvpEventIdsProvider).length;
    final upcomingEvents = ref
        .watch(gardeningEventsProvider)
        .where((e) => !e.isCompleted)
        .length;

    final tasks = ref.watch(gardeningTasksProvider);
    final completedTaskIds = ref.watch(completedTaskIdsProvider);
    final completedTasks = completedTaskIds.length;
    final totalTasks = tasks.length;

    final achievements = ref.watch(progressAchievementsProvider);
    final unlockedCount = achievements.where((a) => a.isUnlocked).length;

    final overallNumerator =
        joinedGardens + completedLessons + registeredEvents + completedTasks;
    final overallDenominator =
        totalGardens + totalLessons + upcomingEvents + totalTasks;
    final overallProgress =
        overallDenominator == 0 ? 0.0 : overallNumerator / overallDenominator;

    // Reactive weekly chart incorporating live completed tasks/lessons
    final weeklyMinutes = [
      20,
      35,
      15 + completedTasks * 6,
      40,
      25 + completedLessons * 8,
      55,
      30 + joinedGardens * 5 + registeredEvents * 5,
    ];

    final stats = [
      (
        label: 'Joined Gardens',
        value: '$joinedGardens',
        sub: 'of $totalGardens local',
        icon: Icons.yard_outlined,
        usePlum: false,
        onTap: () => context.go(AppRoutes.explore),
      ),
      (
        label: 'Completed Lessons',
        value: '$completedLessons',
        sub: 'of $totalLessons guides',
        icon: Icons.menu_book_outlined,
        usePlum: true,
        onTap: () => context.go(AppRoutes.learn),
      ),
      (
        label: 'Registered Events',
        value: '$registeredEvents',
        sub: 'of $upcomingEvents upcoming',
        icon: Icons.event_available_outlined,
        usePlum: false,
        onTap: () => context.push(AppRoutes.events),
      ),
      (
        label: 'Gardening Tasks',
        value: '$completedTasks/$totalTasks',
        sub: 'care checklist',
        icon: Icons.checklist_rounded,
        usePlum: true,
        onTap: () {},
      ),
    ];

    final breakdownItems = [
      (
        label: 'Joined Gardens',
        done: joinedGardens,
        total: totalGardens,
        color: theme.colorScheme.primary,
      ),
      (
        label: 'Completed Lessons',
        done: completedLessons,
        total: totalLessons,
        color: theme.colorScheme.tertiary,
      ),
      (
        label: 'Registered Events',
        done: registeredEvents,
        total: upcomingEvents,
        color: AppColors.dustyPeach,
      ),
      (
        label: 'Gardening Tasks',
        done: completedTasks,
        total: totalTasks,
        color: palette.success,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('My Progress', style: theme.textTheme.headlineSmall),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              // Overall progress ring hero card
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: palette.peachContainer,
                  borderRadius: AppSpacing.cardRadius,
                  border: Border.all(color: palette.border),
                ),
                child: Row(
                  children: [
                    OverallProgressRing(
                      progress: overallProgress,
                      levelLabel: _levelForProgress(overallProgress),
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                              '$unlockedCount / ${achievements.length} Achievements',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.tertiary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Your Growing Journey',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Track gardens joined, guides finished, workshops saved, and daily plant care.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Statistics grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 680 ? 4 : 2;
                  const spacing = AppSpacing.md;
                  final tileWidth =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                          columns;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final stat in stats)
                        SizedBox(
                          width: tileWidth,
                          child: Card(
                            child: InkWell(
                              onTap: stat.onTap,
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: stat.usePlum
                                            ? palette.plumContainer
                                            : palette.peachContainer,
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusSm,
                                        ),
                                      ),
                                      child: Icon(
                                        stat.icon,
                                        size: 20,
                                        color: stat.usePlum
                                            ? theme.colorScheme.tertiary
                                            : palette.terracottaAccent,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      stat.value,
                                      style: theme.textTheme.headlineMedium,
                                    ),
                                    Text(
                                      stat.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelMedium,
                                    ),
                                    Text(
                                      stat.sub,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),

              // Charts (responsive side-by-side on wide screens)
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 720) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: WeeklyActivityBarChart(
                            dailyMinutes: weeklyMinutes,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: ProgressBreakdownCard(items: breakdownItems),
                        ),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      WeeklyActivityBarChart(dailyMinutes: weeklyMinutes),
                      const SizedBox(height: AppSpacing.lg),
                      ProgressBreakdownCard(items: breakdownItems),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Gardening tasks checklist
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Gardening Tasks',
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.tasks),
                    child: const Text('Manage'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '$completedTasks of $totalTasks tasks completed',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              GardeningTasksCard(
                tasks: tasks,
                completedIds: completedTaskIds,
                onToggle: (id) =>
                    ref.read(completedTaskIdsProvider.notifier).toggle(id),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Achievements
              Text('Achievements', style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '$unlockedCount of ${achievements.length} badges unlocked',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              AchievementsSection(achievements: achievements),
            ],
          ),
        ),
      ),
    );
  }
}
