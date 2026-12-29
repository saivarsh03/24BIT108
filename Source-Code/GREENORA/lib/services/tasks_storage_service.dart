import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/storage_keys.dart';
import '../models/gardening_task_item.dart';

/// Injectable local storage contract for full gardening task CRUD persistence.
abstract class TasksStorageService {
  /// Returns `null` when no tasks list has ever been saved yet.
  Future<List<GardeningTaskItem>?> loadTasks();
  Future<void> saveTasks(List<GardeningTaskItem> tasks);
}

/// `SharedPreferences` implementation with safe JSON decoding.
class SharedPrefsTasksStorageService implements TasksStorageService {
  const SharedPrefsTasksStorageService();

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  @override
  Future<List<GardeningTaskItem>?> loadTasks() async {
    try {
      final prefs = await _prefs();
      final raw = prefs.getString(StorageKeys.gardeningTasksList);
      if (raw == null) return null;

      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];

      final parsed = <GardeningTaskItem>[];
      for (final item in decoded) {
        final task = GardeningTaskItem.tryFromJson(item);
        if (task != null) parsed.add(task);
      }
      return parsed;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveTasks(List<GardeningTaskItem> tasks) async {
    try {
      final prefs = await _prefs();
      final encoded = jsonEncode([for (final task in tasks) task.toJson()]);
      await prefs.setString(StorageKeys.gardeningTasksList, encoded);
    } catch (_) {
      // Keep UI responsive even if storage is unavailable.
    }
  }
}
