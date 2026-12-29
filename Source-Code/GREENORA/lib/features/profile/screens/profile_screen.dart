import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';
import '../../../providers/events_provider.dart';
import '../../../providers/gardens_provider.dart';
import '../../../providers/image_picker_provider.dart';
import '../../../providers/learning_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../providers/tasks_provider.dart';
import '../../../providers/theme_provider.dart';
import '../widgets/edit_profile_sheet.dart';

/// User Profile hub displaying editable profile photo & details, joined and
/// saved gardens, learning history, activity history, appearance, and shortcuts.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _quickPickPhoto(BuildContext context, WidgetRef ref) async {
    try {
      final selected =
          await ref.read(imagePickerServiceProvider).pickFromGallery();
      if (selected != null) {
        ref.read(userProfileProvider.notifier).updateAvatar(selected.bytes);
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(content: Text('Profile photo updated!')),
            );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Could not open photo gallery.')),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final themeMode = ref.watch(themeModeProvider);
    final profile = ref.watch(userProfileProvider);

    final allGardens = ref.watch(gardensProvider);
    final joinedIds = ref.watch(joinedGardenIdsProvider);
    final savedIds = ref.watch(favoriteGardenIdsProvider);
    final joinedGardens =
        allGardens.where((g) => joinedIds.contains(g.id)).toList();
    final savedGardens =
        allGardens.where((g) => savedIds.contains(g.id)).toList();

    final allTopics = ref.watch(learningTopicsProvider);
    final completedTopicIds = ref.watch(completedTopicIdsProvider);
    final completedSteps = ref.watch(completedStepsProvider);
    final learningHistory = allTopics.where((topic) {
      final pct =
          computeTopicProgress(topic, completedTopicIds, completedSteps);
      return pct > 0;
    }).toList();

    final allEvents = ref.watch(gardeningEventsProvider);
    final registeredIds = ref.watch(rsvpEventIdsProvider);
    final registeredEvents =
        allEvents.where((e) => registeredIds.contains(e.id)).toList();
    final completedEvents = allEvents.where((e) => e.isCompleted).toList();
    final completedTasks =
        ref.watch(tasksManagerProvider).where((t) => t.isCompleted).toList();

    final activityEntries = <({
      IconData icon,
      String title,
      String subtitle,
      Color tint,
    })>[
      for (final event in registeredEvents)
        (
          icon: Icons.event_available_outlined,
          title: 'Registered: ${event.title}',
          subtitle: '${event.dateLabel} · ${event.timeRange}',
          tint: palette.terracottaAccent,
        ),
      for (final task in completedTasks)
        (
          icon: Icons.task_alt_rounded,
          title: 'Task done: ${task.title}',
          subtitle: task.formattedDueDate,
          tint: palette.success,
        ),
      for (final event in completedEvents)
        (
          icon: Icons.history_rounded,
          title: 'Past event: ${event.title}',
          subtitle: event.dateLabel,
          tint: theme.colorScheme.tertiary,
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('Profile', style: theme.textTheme.headlineMedium),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: TextButton.icon(
              onPressed: () => showEditProfileSheet(context, profile),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            key: const PageStorageKey<String>('profile_scroll'),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              // Profile header card with editable photo & details
              Card(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Stack(
                            children: [
                              profile.avatarBytes != null
                                  ? ClipOval(
                                      child: Image.memory(
                                        profile.avatarBytes!,
                                        width: 72,
                                        height: 72,
                                        fit: BoxFit.cover,
                                        semanticLabel: 'Profile photo',
                                      ),
                                    )
                                  : CircleAvatar(
                                      radius: 36,
                                      backgroundColor: palette.peachContainer,
                                      child: Text(
                                        profile.initials,
                                        style: theme.textTheme.headlineMedium
                                            ?.copyWith(
                                          color: palette.terracottaAccent,
                                        ),
                                      ),
                                    ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Material(
                                  color: AppColors.terracotta,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: () => _quickPickPhoto(context, ref),
                                    customBorder: const CircleBorder(),
                                    child: const Tooltip(
                                      message: 'Change profile photo',
                                      child: Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(
                                          Icons.camera_alt_rounded,
                                          size: 14,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.name,
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: palette.terracottaAccent,
                                    ),
                                    const SizedBox(width: 2),
                                    Expanded(
                                      child: Text(
                                        profile.location,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  profile.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(profile.bio, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton.icon(
                        onPressed: () => showEditProfileSheet(context, profile),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Profile'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Compact live summary stats
              Row(
                children: [
                  Expanded(
                    child: _ProfileStatTile(
                      value: '${joinedGardens.length}',
                      label: 'Joined',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _ProfileStatTile(
                      value: '${savedGardens.length}',
                      label: 'Saved',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _ProfileStatTile(
                      value: '${completedTopicIds.length}',
                      label: 'Guides',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _ProfileStatTile(
                      value: '${registeredEvents.length}',
                      label: 'Events',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // My Progress banner
              Card(
                color: palette.peachContainer,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(AppSpacing.lg),
                  leading: const CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.terracotta,
                    child: Icon(
                      Icons.insights_rounded,
                      color: AppColors.white,
                    ),
                  ),
                  title: Text(
                    'My Progress',
                    style: theme.textTheme.titleMedium,
                  ),
                  subtitle: const Text(
                    'Stats, charts, gardening tasks & achievements',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.myProgress),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Joined & Saved Gardens
              Text(
                'Joined & Saved Gardens',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (joinedGardens.isEmpty && savedGardens.isEmpty)
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.yard_outlined,
                      color: palette.terracottaAccent,
                    ),
                    title: const Text('No gardens joined or saved yet'),
                    subtitle: const Text('Explore local plots to save favorites.'),
                    trailing: TextButton(
                      onPressed: () => context.go(AppRoutes.explore),
                      child: const Text('Explore'),
                    ),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (final g in joinedGardens) ...[
                        ListTile(
                          leading: GreenoraImage(
                            networkUrl: g.photo.networkUrl,
                            fallbackAsset: g.photo.assetPath,
                            width: 44,
                            height: 44,
                            memCacheWidth: 140,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          title: Text(g.name),
                          subtitle: const Text('Joined garden'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () =>
                              context.push(AppRoutes.gardenDetailPath(g.id)),
                        ),
                        const Divider(),
                      ],
                      for (var i = 0; i < savedGardens.length; i++) ...[
                        ListTile(
                          leading: GreenoraImage(
                            networkUrl: savedGardens[i].photo.networkUrl,
                            fallbackAsset: savedGardens[i].photo.assetPath,
                            width: 44,
                            height: 44,
                            memCacheWidth: 140,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          title: Text(savedGardens[i].name),
                          subtitle: const Text('Saved favorite'),
                          trailing: const Icon(
                            Icons.favorite_rounded,
                            size: 18,
                            color: AppColors.terracotta,
                          ),
                          onTap: () => context.push(
                            AppRoutes.gardenDetailPath(savedGardens[i].id),
                          ),
                        ),
                        if (i != savedGardens.length - 1) const Divider(),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.xl),

              // Learning History
              Text('Learning History', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              if (learningHistory.isEmpty)
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.auto_stories_outlined,
                      color: theme.colorScheme.tertiary,
                    ),
                    title: const Text('Start your first gardening guide'),
                    subtitle: const Text('Completed and active lessons appear here.'),
                    trailing: TextButton(
                      onPressed: () => context.go(AppRoutes.learn),
                      child: const Text('Learn'),
                    ),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < learningHistory.length; i++) ...[
                        Builder(
                          builder: (context) {
                            final topic = learningHistory[i];
                            final pct = (computeTopicProgress(
                                      topic,
                                      completedTopicIds,
                                      completedSteps,
                                    ) *
                                    100)
                                .round();
                            return ListTile(
                              leading: Icon(
                                pct == 100
                                    ? Icons.check_circle_rounded
                                    : Icons.menu_book_outlined,
                                color: pct == 100
                                    ? palette.success
                                    : palette.terracottaAccent,
                              ),
                              title: Text(topic.title),
                              subtitle:
                                  Text('${topic.category.label} · $pct%'),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => context.push(
                                AppRoutes.topicDetailPath(topic.id),
                              ),
                            );
                          },
                        ),
                        if (i != learningHistory.length - 1) const Divider(),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.xl),

              // Activity History
              Text('Activity History', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < activityEntries.length; i++) ...[
                      ListTile(
                        leading: Icon(
                          activityEntries[i].icon,
                          color: activityEntries[i].tint,
                        ),
                        title: Text(activityEntries[i].title),
                        subtitle: Text(activityEntries[i].subtitle),
                      ),
                      if (i != activityEntries.length - 1) const Divider(),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Appearance selector
              Card(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Appearance', style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.md),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_outlined),
                            label: Text('System'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined),
                            label: Text('Light'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {themeMode},
                        onSelectionChanged: (selection) {
                          ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(selection.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Quick Navigation Links
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.event_available_outlined),
                      title: Text(
                        'Registered Events (${registeredEvents.length})',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.events),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.checklist_rounded),
                      title: const Text('Gardening Tasks'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.tasks),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.map_outlined),
                      title: const Text('Garden Map'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.gardensMap),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  const _ProfileStatTile({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.md,
        ),
        child: Column(
          children: [
            Text(value, style: theme.textTheme.titleLarge),
            Text(label, style: theme.textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
