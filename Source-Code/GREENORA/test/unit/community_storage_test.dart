import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/core/constants/storage_keys.dart';
import 'package:greenora/models/community_post.dart';
import 'package:greenora/services/community_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PostComment serialization', () {
    test('round-trips valid comment JSON', () {
      final createdAt = DateTime.utc(2026, 12, 29, 10, 30);
      final original = PostComment(
        id: 'c_test',
        authorName: 'Maya Lin',
        text: 'Great harvest today!',
        createdAt: createdAt,
      );

      final parsed = PostComment.tryFromJson(original.toJson());
      expect(parsed, isNotNull);
      expect(parsed!.id, 'c_test');
      expect(parsed.authorName, 'Maya Lin');
      expect(parsed.text, 'Great harvest today!');
      expect(parsed.createdAt, createdAt);
    });

    test('returns null on malformed comment payload', () {
      expect(PostComment.tryFromJson('invalid'), isNull);
      expect(PostComment.tryFromJson({'id': 'x'}), isNull);
      expect(
        PostComment.tryFromJson({
          'id': 'x',
          'authorName': 'A',
          'text': 'B',
          'createdAt': 'not-a-date',
        }),
        isNull,
      );
    });
  });

  group('SharedPrefsCommunityStorageService', () {
    const service = SharedPrefsCommunityStorageService();

    test('saves and restores likes, unlikes, and comments', () async {
      SharedPreferences.setMockInitialValues({});

      await service.saveLikedPostIds({'post_1', 'ann_1'});
      await service.saveAddedComments({
        'post_1': [
          PostComment(
            id: 'c_99',
            authorName: 'You',
            text: 'Saved comment',
            createdAt: DateTime.utc(2026, 12, 29, 12),
          ),
        ],
      });

      final loaded = await service.load();
      expect(loaded.likedPostIds, {'post_1', 'ann_1'});
      expect(loaded.addedCommentsByPost['post_1']?.length, 1);
      expect(loaded.addedCommentsByPost['post_1']!.first.text, 'Saved comment');

      // Unlike post_1 and confirm update persists
      await service.saveLikedPostIds({'ann_1'});
      final reloaded = await service.load();
      expect(reloaded.likedPostIds, {'ann_1'});
    });

    test('recovers safely from corrupted JSON', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.communityComments: '{not valid json',
      });

      final loaded = await service.load();
      expect(loaded.addedCommentsByPost, isEmpty);
      expect(loaded.likedPostIds, isEmpty);
    });
  });
}
