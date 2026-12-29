import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../providers/events_provider.dart';
import '../../../providers/gardens_provider.dart';
import '../../../providers/learning_provider.dart';
import '../../../providers/theme_provider.dart';

/// Profile tab screen for member overview, preferences, and theme mode.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final themeMode = ref.watch(themeModeProvider);
    final registeredCount = ref.watch(rsvpEventIdsProvider).length;
    final favoriteCount = ref.watch(favoriteGardenIdsProvider).length;
    final completedGuides = ref.watch(completedTopicIdsProvider).length;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('Profile', style: theme.textTheme.headlineMedium),
      ),
      body: ListView(
        key: const PageStorageKey<String>('profile_scroll'),
        padding: AppSpacing.screenPadding,
        children: [
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: palette.peachContainer,
                    child: Icon(
                      Icons.person_rounded,
                      size: AppSpacing.iconLg,
                      color: palette.terracottaAccent,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GREENORA Member',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Botanical Enthusiast · Local Mode',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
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
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.event_available_outlined),
                  title: Text('Registered Events ($registeredCount)'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.events),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.favorite_border_rounded),
                  title: Text('Favorite Gardens ($favoriteCount)'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go(AppRoutes.explore),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.auto_stories_outlined),
                  title: Text('Completed Guides ($completedGuides)'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go(AppRoutes.learn),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.map_outlined),
                  title: const Text('Garden Map'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.gardensMap),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.checklist_rounded),
                  title: const Text('Gardening Tasks'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.tasks),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
