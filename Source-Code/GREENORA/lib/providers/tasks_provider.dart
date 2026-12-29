import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/gardening_task_item.dart';
import '../services/tasks_storage_service.dart';
import 'database_provider.dart';

/// Injectable storage provider for Gardening Tasks persistence.
final tasksStorageServiceProvider = Provider<TasksStorageService>((ref) {
  return const SharedPrefsTasksStorageService();
});

/// Manages full CRUD (create, edit, complete/reopen, delete) for gardening
/// tasks with immediate local persistence via `SharedPreferences`.
class TasksManagerNotifier extends Notifier<List<GardeningTaskItem>> {
  bool _touched = false;

  @override
  List<GardeningTaskItem> build() {
    _touched = false;
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      final stored = db.readTasks();
      if (stored != null) return stored;
      final seeded = _defaultTasks();
      unawaited(db.writeTasks(seeded));
      return seeded;
    }
    final seeded = _defaultTasks();
    unawaited(_hydrate());
    return seeded;
  }

  Future<void> _hydrate() async {
    final loaded = await ref.read(tasksStorageServiceProvider).loadTasks();
    if (!ref.mounted || _touched || loaded == null) return;
    state = loaded;
  }

  void _save(List<GardeningTaskItem> next) {
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      unawaited(db.writeTasks(next));
    }
    unawaited(ref.read(tasksStorageServiceProvider).saveTasks(next));
  }

  void addTask({
    required String title,
    required String description,
    required DateTime dueDate,
  }) {
    _touched = true;
    final now = DateTime.now();
    final task = GardeningTaskItem(
      id: 'task_${now.microsecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      dueDate: dueDate,
      createdAt: now,
    );
    final next = [task, ...state];
    state = next;
    _save(next);
  }

  void updateTask({
    required String id,
    required String title,
    required String description,
    required DateTime dueDate,
  }) {
    _touched = true;
    final next = [
      for (final task in state)
        if (task.id == id)
          task.copyWith(
            title: title.trim(),
            description: description.trim(),
            dueDate: dueDate,
          )
        else
          task,
    ];
    state = next;
    _save(next);
  }

  void toggleCompleted(String id) {
    _touched = true;
    final next = [
      for (final task in state)
        if (task.id == id)
          task.copyWith(isCompleted: !task.isCompleted)
        else
          task,
    ];
    state = next;
    _save(next);
  }

  void deleteTask(String id) {
    _touched = true;
    final next = state.where((task) => task.id != id).toList();
    state = next;
    _save(next);
  }

  List<GardeningTaskItem> _defaultTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      GardeningTaskItem(
        id: 'task_water_herbs',
        title: 'Water balcony herb pots',
        description: 'Check top 2 inches of terracotta soil before soaking.',
        dueDate: today,
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      GardeningTaskItem(
        id: 'task_turn_compost',
        title: 'Turn outdoor compost bin',
        description: 'Mix outer dry leaves toward the warm center for airflow.',
        dueDate: today,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      GardeningTaskItem(
        id: 'task_prune_lavender',
        title: 'Prune spent lavender blooms',
        description: 'Snip gently above fresh green nodes with clean shears.',
        dueDate: today.add(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
      GardeningTaskItem(
        id: 'task_rotate_indoors',
        title: 'Rotate sunlit indoor greens',
        description: 'Quarter-turn pots so stems grow balanced toward light.',
        dueDate: today.add(const Duration(days: 3)),
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      GardeningTaskItem(
        id: 'task_seedling_mist',
        title: 'Check heirloom seedling trays',
        description: 'Keep surface lightly damp and well ventilated.',
        dueDate: today.add(const Duration(days: 5)),
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    ];
  }
}

final tasksManagerProvider =
    NotifierProvider<TasksManagerNotifier, List<GardeningTaskItem>>(
  TasksManagerNotifier.new,
);
