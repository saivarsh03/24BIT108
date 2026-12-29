import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/storage_keys.dart';

/// Persisted snapshot of user learning progress and bookmarks.
class PersistedLearningState {
  const PersistedLearningState({
    this.completedTopicIds = const {},
    this.completedStepsByTopic = const {},
    this.bookmarkedTopicIds = const {},
  });

  final Set<String> completedTopicIds;
  final Map<String, Set<int>> completedStepsByTopic;
  final Set<String> bookmarkedTopicIds;
}

/// Injectable local storage contract for Learning Hub progress.
abstract class LearningStorageService {
  Future<PersistedLearningState> load();
  Future<void> saveCompletedTopics(Set<String> topicIds);
  Future<void> saveCompletedSteps(Map<String, Set<int>> stepsByTopic);
  Future<void> saveBookmarkedTopics(Set<String> topicIds);
}

/// `SharedPreferences` implementation with safe decoding on malformed JSON.
class SharedPrefsLearningStorageService implements LearningStorageService {
  const SharedPrefsLearningStorageService();

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  @override
  Future<PersistedLearningState> load() async {
    try {
      final prefs = await _prefs();
      final completedTopics = (prefs
                  .getStringList(StorageKeys.learningCompletedTopics) ??
              const <String>[])
          .toSet();
      final bookmarkedTopics = (prefs
                  .getStringList(StorageKeys.learningBookmarkedTopics) ??
              const <String>[])
          .toSet();

      final Map<String, Set<int>> stepsByTopic = {};
      final rawSteps = prefs.getString(StorageKeys.learningCompletedSteps);
      if (rawSteps != null && rawSteps.isNotEmpty) {
        final decoded = jsonDecode(rawSteps);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final topicId = entry.key;
            final value = entry.value;
            if (topicId is! String || value is! List) continue;
            final indices = value.whereType<int>().toSet();
            if (indices.isNotEmpty) {
              stepsByTopic[topicId] = indices;
            }
          }
        }
      }

      return PersistedLearningState(
        completedTopicIds: completedTopics,
        completedStepsByTopic: stepsByTopic,
        bookmarkedTopicIds: bookmarkedTopics,
      );
    } catch (_) {
      return const PersistedLearningState();
    }
  }

  @override
  Future<void> saveCompletedTopics(Set<String> topicIds) async {
    try {
      final prefs = await _prefs();
      await prefs.setStringList(
        StorageKeys.learningCompletedTopics,
        topicIds.toList()..sort(),
      );
    } catch (_) {
      // Keep UI responsive even if storage is unavailable.
    }
  }

  @override
  Future<void> saveCompletedSteps(Map<String, Set<int>> stepsByTopic) async {
    try {
      final prefs = await _prefs();
      final encoded = <String, List<int>>{
        for (final entry in stepsByTopic.entries)
          if (entry.value.isNotEmpty)
            entry.key: (entry.value.toList()..sort()),
      };
      await prefs.setString(
        StorageKeys.learningCompletedSteps,
        jsonEncode(encoded),
      );
    } catch (_) {
      // Keep UI responsive even if storage is unavailable.
    }
  }

  @override
  Future<void> saveBookmarkedTopics(Set<String> topicIds) async {
    try {
      final prefs = await _prefs();
      await prefs.setStringList(
        StorageKeys.learningBookmarkedTopics,
        topicIds.toList()..sort(),
      );
    } catch (_) {
      // Keep UI responsive even if storage is unavailable.
    }
  }
}
