import 'dart:convert';

import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/community_post.dart';
import '../models/gardening_task_item.dart';
import '../models/user_profile.dart';

/// Named Hive boxes covering all 9 offline-first GREENORA data domains.
abstract final class DbBoxes {
  static const String profile = 'greenora_profile';
  static const String gardens = 'greenora_gardens';
  static const String favorites = 'greenora_favorites';
  static const String posts = 'greenora_posts';
  static const String likes = 'greenora_likes';
  static const String comments = 'greenora_comments';
  static const String learning = 'greenora_learning';
  static const String tasks = 'greenora_tasks';
  static const String events = 'greenora_events';
  static const String notifications = 'greenora_notifications';

  static const List<String> all = [
    profile,
    gardens,
    favorites,
    posts,
    likes,
    comments,
    learning,
    tasks,
    events,
    notifications,
  ];
}

/// Offline-first local database backed by Hive CE (works on Android, iOS,
/// Web/IndexedDB, macOS, Windows, Linux, and Dart VM tests).
///
/// Persists all 9 domains:
/// 1. Profiles
/// 2. Gardens (joined IDs + offline summary cache)
/// 3. Favourites (favorite garden IDs)
/// 4. Posts (user-created community posts & device photos)
/// 5. Likes
/// 6. Comments
/// 7. Learning progress (completed topics, checked steps, bookmarks)
/// 8. Tasks
/// 9. Event registrations
class GreenoraLocalDatabase {
  GreenoraLocalDatabase._();

  static final GreenoraLocalDatabase instance = GreenoraLocalDatabase._();

  bool _initialized = false;
  bool get isReady => _initialized;

  /// Initializes Hive CE for Flutter apps (mobile, desktop, and web).
  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    await _openAllBoxes();
    _initialized = true;
  }

  /// Initializes Hive CE at [path] for isolated disk-backed unit tests.
  Future<void> initAtPath(String path) async {
    if (_initialized) {
      await close();
    }
    Hive.init(path);
    await _openAllBoxes();
    _initialized = true;
  }

  Future<void> _openAllBoxes() async {
    for (final name in DbBoxes.all) {
      if (!Hive.isBoxOpen(name)) {
        await Hive.openBox<String>(name);
      }
    }
  }

  Box<String>? _box(String name) {
    if (!_initialized || !Hive.isBoxOpen(name)) return null;
    return Hive.box<String>(name);
  }

  Future<void> close() async {
    for (final name in DbBoxes.all) {
      if (Hive.isBoxOpen(name)) {
        await Hive.box<String>(name).close();
      }
    }
    _initialized = false;
  }

  Future<void> clearAll() async {
    for (final name in DbBoxes.all) {
      await _box(name)?.clear();
    }
  }

  // ── 1. Profiles ────────────────────────────────────────────────────────────
  UserProfile? readProfile() {
    final raw = _box(DbBoxes.profile)?.get('current');
    if (raw == null) return null;
    try {
      return UserProfile.tryFromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> writeProfile(UserProfile profile) async {
    await _box(DbBoxes.profile)?.put('current', jsonEncode(profile.toJson()));
  }

  // ── 2. Gardens (joined IDs + offline cache metadata) ───────────────────────
  Set<String> readJoinedGardenIds() => _readStringSet(DbBoxes.gardens, 'joined');

  Future<void> writeJoinedGardenIds(Set<String> ids) =>
      _writeStringSet(DbBoxes.gardens, 'joined', ids);

  Future<void> cacheGardenNames(Map<String, String> idToName) async {
    await _box(DbBoxes.gardens)?.put('catalog_names', jsonEncode(idToName));
  }

  Map<String, String> readCachedGardenNames() {
    final raw = _box(DbBoxes.gardens)?.get('catalog_names');
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final e in decoded.entries)
          if (e.key is String && e.value is String)
            e.key as String: e.value as String,
      };
    } catch (_) {
      return {};
    }
  }

  // ── 3. Favourites ──────────────────────────────────────────────────────────
  Set<String> readFavoriteGardenIds() =>
      _readStringSet(DbBoxes.favorites, 'garden_ids');

  Future<void> writeFavoriteGardenIds(Set<String> ids) =>
      _writeStringSet(DbBoxes.favorites, 'garden_ids', ids);

  // ── 4. Posts (user-created community posts) ────────────────────────────────
  List<CommunityPost> readUserPosts() {
    final raw = _box(DbBoxes.posts)?.get('user_posts');
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final posts = <CommunityPost>[];
      for (final item in decoded) {
        final parsed = CommunityPost.tryFromJson(item);
        if (parsed != null) posts.add(parsed);
      }
      return posts;
    } catch (_) {
      return const [];
    }
  }

  Future<void> writeUserPosts(List<CommunityPost> posts) async {
    final serialized = [for (final p in posts) p.toJson()];
    await _box(DbBoxes.posts)?.put('user_posts', jsonEncode(serialized));
  }

  // ── 5. Likes ───────────────────────────────────────────────────────────────
  Set<String> readLikedPostIds() => _readStringSet(DbBoxes.likes, 'post_ids');

  Future<void> writeLikedPostIds(Set<String> ids) =>
      _writeStringSet(DbBoxes.likes, 'post_ids', ids);

  // ── 6. Comments ────────────────────────────────────────────────────────────
  Map<String, List<PostComment>> readAddedComments() {
    final raw = _box(DbBoxes.comments)?.get('by_post');
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final result = <String, List<PostComment>>{};
      for (final entry in decoded.entries) {
        if (entry.key is! String || entry.value is! List) continue;
        final list = <PostComment>[];
        for (final item in entry.value as List) {
          final parsed = PostComment.tryFromJson(item);
          if (parsed != null) list.add(parsed);
        }
        if (list.isNotEmpty) result[entry.key as String] = list;
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> writeAddedComments(
    Map<String, List<PostComment>> commentsByPost,
  ) async {
    final serialized = <String, List<Map<String, dynamic>>>{
      for (final entry in commentsByPost.entries)
        entry.key: [for (final c in entry.value) c.toJson()],
    };
    await _box(DbBoxes.comments)?.put('by_post', jsonEncode(serialized));
  }

  // ── 7. Learning progress ───────────────────────────────────────────────────
  Set<String> readCompletedTopicIds() =>
      _readStringSet(DbBoxes.learning, 'completed_topics');

  Future<void> writeCompletedTopicIds(Set<String> ids) =>
      _writeStringSet(DbBoxes.learning, 'completed_topics', ids);

  Set<String> readBookmarkedTopicIds() =>
      _readStringSet(DbBoxes.learning, 'bookmarked_topics');

  Future<void> writeBookmarkedTopicIds(Set<String> ids) =>
      _writeStringSet(DbBoxes.learning, 'bookmarked_topics', ids);

  Map<String, Set<int>> readCompletedSteps() {
    final raw = _box(DbBoxes.learning)?.get('completed_steps');
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final result = <String, Set<int>>{};
      for (final entry in decoded.entries) {
        if (entry.key is! String || entry.value is! List) continue;
        final indices = (entry.value as List).whereType<int>().toSet();
        if (indices.isNotEmpty) result[entry.key as String] = indices;
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> writeCompletedSteps(Map<String, Set<int>> stepsByTopic) async {
    final encoded = <String, List<int>>{
      for (final entry in stepsByTopic.entries)
        if (entry.value.isNotEmpty)
          entry.key: (entry.value.toList()..sort()),
    };
    await _box(DbBoxes.learning)?.put('completed_steps', jsonEncode(encoded));
  }

  // ── 8. Tasks ───────────────────────────────────────────────────────────────
  List<GardeningTaskItem>? readTasks() {
    final raw = _box(DbBoxes.tasks)?.get('items');
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final tasks = <GardeningTaskItem>[];
      for (final item in decoded) {
        final parsed = GardeningTaskItem.tryFromJson(item);
        if (parsed != null) tasks.add(parsed);
      }
      return tasks;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeTasks(List<GardeningTaskItem> tasks) async {
    final encoded = jsonEncode([for (final t in tasks) t.toJson()]);
    await _box(DbBoxes.tasks)?.put('items', encoded);
  }

  // ── 9. Event registrations ─────────────────────────────────────────────────
  Set<String> readRegisteredEventIds() =>
      _readStringSet(DbBoxes.events, 'registered_ids');

  Future<void> writeRegisteredEventIds(Set<String> ids) =>
      _writeStringSet(DbBoxes.events, 'registered_ids', ids);

  // ── 10. Notifications read status ──────────────────────────────────────────
  Set<String> readReadNotificationIds() =>
      _readStringSet(DbBoxes.notifications, 'read_ids');

  Future<void> writeReadNotificationIds(Set<String> ids) =>
      _writeStringSet(DbBoxes.notifications, 'read_ids', ids);

  // ── Shared helpers ─────────────────────────────────────────────────────────
  Set<String> _readStringSet(String boxName, String key) {
    final raw = _box(boxName)?.get(key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return {};
      return decoded.whereType<String>().toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeStringSet(
    String boxName,
    String key,
    Set<String> values,
  ) async {
    final sorted = values.toList()..sort();
    await _box(boxName)?.put(key, jsonEncode(sorted));
  }
}
