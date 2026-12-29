import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/storage_keys.dart';

/// Injectable local storage contract for event registrations.
abstract class EventsStorageService {
  Future<Set<String>> loadRegisteredEventIds();
  Future<void> saveRegisteredEventIds(Set<String> eventIds);
}

/// `SharedPreferences` implementation for persisting event registrations.
class SharedPrefsEventsStorageService implements EventsStorageService {
  const SharedPrefsEventsStorageService();

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  @override
  Future<Set<String>> loadRegisteredEventIds() async {
    try {
      final prefs = await _prefs();
      return (prefs.getStringList(StorageKeys.registeredEventIds) ??
              const <String>[])
          .toSet();
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> saveRegisteredEventIds(Set<String> eventIds) async {
    try {
      final prefs = await _prefs();
      await prefs.setStringList(
        StorageKeys.registeredEventIds,
        eventIds.toList()..sort(),
      );
    } catch (_) {
      // Keep UI responsive even if storage is unavailable.
    }
  }
}
