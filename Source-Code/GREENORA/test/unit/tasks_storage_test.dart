import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/core/constants/storage_keys.dart';
import 'package:greenora/models/gardening_task_item.dart';
import 'package:greenora/services/tasks_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const service = SharedPrefsTasksStorageService();

  test('returns null when no tasks have been saved yet', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await service.loadTasks(), isNull);
  });

  test('saves and restores task list including empty list state', () async {
    SharedPreferences.setMockInitialValues({});

    final task = GardeningTaskItem(
      id: 't_1',
      title: 'Mulch tomato bed',
      description: 'Spread 2 inches of straw around stems.',
      dueDate: DateTime.utc(2026, 12, 30),
      createdAt: DateTime.utc(2026, 12, 29, 9),
      isCompleted: true,
    );

    await service.saveTasks([task]);
    final loaded = await service.loadTasks();
    expect(loaded, isNotNull);
    expect(loaded!.length, 1);
    expect(loaded.first.title, 'Mulch tomato bed');
    expect(loaded.first.isCompleted, isTrue);

    await service.saveTasks(const []);
    final emptied = await service.loadTasks();
    expect(emptied, isNotNull);
    expect(emptied, isEmpty);
  });

  test('returns empty list safely on corrupted JSON array', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.gardeningTasksList: '{"not":"a list"}',
    });

    final loaded = await service.loadTasks();
    expect(loaded, isEmpty);
  });
}
