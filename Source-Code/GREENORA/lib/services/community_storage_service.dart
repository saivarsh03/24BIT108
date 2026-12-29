import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/storage_keys.dart';
import '../models/community_post.dart';

/// Persisted snapshot of user likes and user-created comments.
class PersistedCommunityInteractions {
  const PersistedCommunityInteractions({
    this.likedPostIds = const {},
    this.addedCommentsByPost = const {},
  });

  final Set<String> likedPostIds;
  final Map<String, List<PostComment>> addedCommentsByPost;
}

/// Injectable local storage contract for community likes and comments.
abstract class CommunityStorageService {
  Future<PersistedCommunityInteractions> load();
  Future<void> saveLikedPostIds(Set<String> likedIds);
  Future<void> saveAddedComments(Map<String, List<PostComment>> commentsByPost);
}

/// `SharedPreferences` implementation with safe decoding on corrupted data.
class SharedPrefsCommunityStorageService implements CommunityStorageService {
  const SharedPrefsCommunityStorageService();

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  @override
  Future<PersistedCommunityInteractions> load() async {
    try {
      final prefs = await _prefs();
      final likedIds =
          (prefs.getStringList(StorageKeys.communityLikes) ?? const <String>[])
              .toSet();

      final rawComments = prefs.getString(StorageKeys.communityComments);
      final Map<String, List<PostComment>> commentsByPost = {};

      if (rawComments != null && rawComments.isNotEmpty) {
        final decoded = jsonDecode(rawComments);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final postId = entry.key;
            final value = entry.value;
            if (postId is! String || value is! List) continue;
            final parsed = <PostComment>[];
            for (final item in value) {
              final comment = PostComment.tryFromJson(item);
              if (comment != null) parsed.add(comment);
            }
            if (parsed.isNotEmpty) {
              commentsByPost[postId] = parsed;
            }
          }
        }
      }

      return PersistedCommunityInteractions(
        likedPostIds: likedIds,
        addedCommentsByPost: commentsByPost,
      );
    } catch (_) {
      return const PersistedCommunityInteractions();
    }
  }

  @override
  Future<void> saveLikedPostIds(Set<String> likedIds) async {
    try {
      final prefs = await _prefs();
      await prefs.setStringList(
        StorageKeys.communityLikes,
        likedIds.toList()..sort(),
      );
    } catch (_) {
      // Fail silently so UI stays responsive even if storage is unavailable.
    }
  }

  @override
  Future<void> saveAddedComments(
    Map<String, List<PostComment>> commentsByPost,
  ) async {
    try {
      final prefs = await _prefs();
      final serialized = <String, List<Map<String, dynamic>>>{
        for (final entry in commentsByPost.entries)
          entry.key: [for (final c in entry.value) c.toJson()],
      };
      await prefs.setString(
        StorageKeys.communityComments,
        jsonEncode(serialized),
      );
    } catch (_) {
      // Fail silently so UI stays responsive even if storage is unavailable.
    }
  }
}
