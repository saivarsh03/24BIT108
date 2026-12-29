import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/storage_keys.dart';
import 'events_provider.dart';
import 'gardens_provider.dart';
import 'learning_provider.dart';

/// Practical daily or weekly gardening task shown on My Progress.
class GardeningTask {
  const GardeningTask({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.dueLabel,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String dueLabel;
  final IconData icon;
}

/// Unlockable milestone achievement driven by real user progress.
class ProgressAchievement {
  const ProgressAchievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.isUnlocked,
    required this.progressText,
    required this.progressRatio,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool isUnlocked;
  final String progressText;
  final double progressRatio;
}

/// Default gardening task checklist.
final gardeningTasksProvider = Provider<List<GardeningTask>>((ref) {
  return const [
    GardeningTask(
      id: 'task_water_herbs',
      title: 'Water balcony herb pots',
      subtitle: 'Check top 2 inches of terracotta soil first',
      dueLabel: 'Today',
      icon: Icons.water_drop_outlined,
    ),
    GardeningTask(
      id: 'task_turn_compost',
      title: 'Turn outdoor compost bin',
      subtitle: 'Mix outer dry leaves into the warm center',
      dueLabel: 'Today',
      icon: Icons.recycling_rounded,
    ),
    GardeningTask(
      id: 'task_prune_lavender',
      title: 'Prune spent lavender blooms',
      subtitle: 'Snip gently above fresh green nodes',
      dueLabel: 'Tomorrow',
      icon: Icons.content_cut_outlined,
    ),
    GardeningTask(
      id: 'task_rotate_indoors',
      title: 'Rotate sunlit indoor greens',
      subtitle: 'Quarter-turn pots for balanced stem growth',
      dueLabel: 'This week',
      icon: Icons.wb_sunny_outlined,
    ),
    GardeningTask(
      id: 'task_seedling_mist',
      title: 'Check heirloom seedling trays',
      subtitle: 'Keep surface damp and well ventilated',
      dueLabel: 'This week',
      icon: Icons.spa_outlined,
    ),
  ];
});

/// Tracks completed gardening tasks locally via `SharedPreferences`.
class CompletedTasksNotifier extends Notifier<Set<String>> {
  bool _touched = false;

  @override
  Set<String> build() {
    _touched = false;
    unawaited(_hydrate());
    return {};
  }

  Future<void> _hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved =
          (prefs.getStringList(StorageKeys.completedTaskIds) ?? const [])
              .toSet();
      if (!ref.mounted || _touched) return;
      if (saved.isNotEmpty) {
        state = saved;
      }
    } catch (_) {
      // Keep UI responsive if storage is unavailable.
    }
  }

  void toggle(String taskId) {
    _touched = true;
    final next = {...state};
    if (next.contains(taskId)) {
      next.remove(taskId);
    } else {
      next.add(taskId);
    }
    state = next;
    unawaited(_persist(next));
  }

  Future<void> _persist(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        StorageKeys.completedTaskIds,
        ids.toList()..sort(),
      );
    } catch (_) {
      // Keep UI responsive if storage is unavailable.
    }
  }
}

final completedTaskIdsProvider =
    NotifierProvider<CompletedTasksNotifier, Set<String>>(
  CompletedTasksNotifier.new,
);

/// Dynamically computed achievements synced with live app activity.
final progressAchievementsProvider = Provider<List<ProgressAchievement>>((ref) {
  final joinedGardens = ref.watch(joinedGardenIdsProvider).length;
  final completedLessons = ref.watch(completedTopicIdsProvider).length;
  final totalLessons = ref.watch(learningTopicsProvider).length;
  final registeredEvents = ref.watch(rsvpEventIdsProvider).length;
  final completedTasks = ref.watch(completedTaskIdsProvider).length;

  final lessonTarget = totalLessons == 0 ? 1 : (totalLessons / 2).ceil();

  return [
    ProgressAchievement(
      id: 'ach_first_root',
      title: 'First Root',
      description: 'Join your first community garden.',
      icon: Icons.yard_outlined,
      isUnlocked: joinedGardens >= 1,
      progressText: '${joinedGardens.clamp(0, 1)} / 1',
      progressRatio: (joinedGardens / 1).clamp(0.0, 1.0),
    ),
    ProgressAchievement(
      id: 'ach_curious_grower',
      title: 'Curious Grower',
      description: 'Complete your first Learning Hub guide.',
      icon: Icons.menu_book_outlined,
      isUnlocked: completedLessons >= 1,
      progressText: '${completedLessons.clamp(0, 1)} / 1',
      progressRatio: (completedLessons / 1).clamp(0.0, 1.0),
    ),
    ProgressAchievement(
      id: 'ach_event_explorer',
      title: 'Event Explorer',
      description: 'Register for an upcoming activity.',
      icon: Icons.event_available_outlined,
      isUnlocked: registeredEvents >= 1,
      progressText: '${registeredEvents.clamp(0, 1)} / 1',
      progressRatio: (registeredEvents / 1).clamp(0.0, 1.0),
    ),
    ProgressAchievement(
      id: 'ach_daily_ritual',
      title: 'Daily Ritual',
      description: 'Finish 3 gardening care tasks.',
      icon: Icons.water_drop_outlined,
      isUnlocked: completedTasks >= 3,
      progressText: '${completedTasks.clamp(0, 3)} / 3',
      progressRatio: (completedTasks / 3).clamp(0.0, 1.0),
    ),
    ProgressAchievement(
      id: 'ach_garden_steward',
      title: 'Garden Steward',
      description: 'Join 3 different local gardens.',
      icon: Icons.groups_outlined,
      isUnlocked: joinedGardens >= 3,
      progressText: '${joinedGardens.clamp(0, 3)} / 3',
      progressRatio: (joinedGardens / 3).clamp(0.0, 1.0),
    ),
    ProgressAchievement(
      id: 'ach_master_botanist',
      title: 'Master Botanist',
      description: 'Complete half of the Learning Hub.',
      icon: Icons.workspace_premium_outlined,
      isUnlocked: completedLessons >= lessonTarget,
      progressText: '${completedLessons.clamp(0, lessonTarget)} / $lessonTarget',
      progressRatio: (completedLessons / lessonTarget).clamp(0.0, 1.0),
    ),
  ];
});
