import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/core/constants/garden_photos.dart';
import 'package:greenora/models/community_post.dart';
import 'package:greenora/models/gardening_task_item.dart';
import 'package:greenora/models/user_profile.dart';
import 'package:greenora/services/local_database.dart';

void main() {
  late Directory tempDir;
  final db = GreenoraLocalDatabase.instance;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('greenora_hive_test_');
    await db.initAtPath(tempDir.path);
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('persists all 9 domains across closing and reopening Hive from disk',
      () async {
    final avatarBytes = Uint8List.fromList([1, 2, 3, 4]);
    final postImageBytes = Uint8List.fromList([5, 6, 7, 8]);

    // 1. Profile
    await db.writeProfile(
      UserProfile(
        name: 'Maya Lin',
        bio: 'Composter & herb grower',
        location: 'Westside',
        email: 'maya@greenora.app',
        avatarBytes: avatarBytes,
      ),
    );

    // 2. Gardens
    await db.writeJoinedGardenIds({'garden_clay_sage', 'garden_plum_blossom'});
    await db.cacheGardenNames({'garden_clay_sage': 'Clay & Sage Courtyard'});

    // 3. Favourites
    await db.writeFavoriteGardenIds({'garden_riverfront_commons'});

    // 4. Posts
    await db.writeUserPosts([
      CommunityPost(
        id: 'u_post_1',
        type: CommunityPostType.post,
        authorName: 'Maya Lin',
        authorRole: 'Member',
        topic: 'Harvest',
        title: 'Balcony Peppers',
        body: 'Picked my first crisp batch today!',
        createdAt: DateTime.utc(2026, 12, 29, 8, 30),
        likeCount: 0,
        photo: GardenPhotos.vegetables,
        localImageBytes: postImageBytes,
      ),
    ]);

    // 5. Likes
    await db.writeLikedPostIds({'post_1', 'ann_1'});

    // 6. Comments
    await db.writeAddedComments({
      'post_1': [
        PostComment(
          id: 'c_db_1',
          authorName: 'Maya Lin',
          text: 'Stored in Hive!',
          createdAt: DateTime.utc(2026, 12, 29, 9),
        ),
      ],
    });

    // 7. Learning progress
    await db.writeCompletedTopicIds({'topic_compost_basics'});
    await db.writeBookmarkedTopicIds({'topic_watering_rituals'});
    await db.writeCompletedSteps({
      'topic_first_pot': {0, 2},
    });

    // 8. Tasks
    await db.writeTasks([
      GardeningTaskItem(
        id: 'task_db_1',
        title: 'Water rosemary',
        description: 'Check clay pot dryness first.',
        dueDate: DateTime.utc(2026, 12, 30),
        createdAt: DateTime.utc(2026, 12, 29, 10),
        isCompleted: true,
      ),
    ]);

    // 9. Event registrations
    await db.writeRegisteredEventIds({'evt_1', 'evt_2'});

    // Simulate full app close & restart from disk
    await db.close();
    expect(db.isReady, isFalse);

    await db.initAtPath(tempDir.path);
    expect(db.isReady, isTrue);

    // Assert every single domain survived restart intact
    final profile = db.readProfile();
    expect(profile?.name, 'Maya Lin');
    expect(profile?.avatarBytes, avatarBytes);

    expect(
      db.readJoinedGardenIds(),
      {'garden_clay_sage', 'garden_plum_blossom'},
    );
    expect(
      db.readCachedGardenNames()['garden_clay_sage'],
      'Clay & Sage Courtyard',
    );
    expect(db.readFavoriteGardenIds(), {'garden_riverfront_commons'});

    final posts = db.readUserPosts();
    expect(posts.length, 1);
    expect(posts.first.title, 'Balcony Peppers');
    expect(posts.first.localImageBytes, postImageBytes);

    expect(db.readLikedPostIds(), {'post_1', 'ann_1'});
    expect(db.readAddedComments()['post_1']?.first.text, 'Stored in Hive!');

    expect(db.readCompletedTopicIds(), {'topic_compost_basics'});
    expect(db.readBookmarkedTopicIds(), {'topic_watering_rituals'});
    expect(db.readCompletedSteps()['topic_first_pot'], {0, 2});

    final tasks = db.readTasks();
    expect(tasks?.length, 1);
    expect(tasks?.first.title, 'Water rosemary');
    expect(tasks?.first.isCompleted, isTrue);

    expect(db.readRegisteredEventIds(), {'evt_1', 'evt_2'});
  });

  test('clearAll removes all persisted records across every box', () async {
    await db.writeFavoriteGardenIds({'garden_clay_sage'});
    await db.writeRegisteredEventIds({'evt_1'});
    await db.clearAll();

    expect(db.readFavoriteGardenIds(), isEmpty);
    expect(db.readRegisteredEventIds(), isEmpty);
    expect(db.readProfile(), isNull);
    expect(db.readTasks(), isNull);
  });
}
