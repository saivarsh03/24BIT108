import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/core/constants/storage_keys.dart';
import 'package:greenora/services/learning_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const service = SharedPrefsLearningStorageService();

  test('saves and restores completed topics, steps, and bookmarks', () async {
    SharedPreferences.setMockInitialValues({});

    await service.saveCompletedTopics({'topic_compost_basics'});
    await service.saveCompletedSteps({
      'topic_first_pot': {0, 2},
      'topic_compost_basics': {0, 1, 2, 3},
    });
    await service.saveBookmarkedTopics({'topic_watering_rituals'});

    final loaded = await service.load();
    expect(loaded.completedTopicIds, {'topic_compost_basics'});
    expect(loaded.completedStepsByTopic['topic_first_pot'], {0, 2});
    expect(loaded.completedStepsByTopic['topic_compost_basics'], {0, 1, 2, 3});
    expect(loaded.bookmarkedTopicIds, {'topic_watering_rituals'});
  });

  test('recovers gracefully from corrupted learning progress JSON', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.learningCompletedSteps: '{corrupted-json',
    });

    final loaded = await service.load();
    expect(loaded.completedStepsByTopic, isEmpty);
    expect(loaded.completedTopicIds, isEmpty);
    expect(loaded.bookmarkedTopicIds, isEmpty);
  });
}
