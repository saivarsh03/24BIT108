import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/garden_photos.dart';
import '../models/community_post.dart';
import '../services/community_storage_service.dart';
import 'database_provider.dart';

/// Injectable storage provider for likes and comments persistence.
final communityStorageServiceProvider = Provider<CommunityStorageService>((ref) {
  return const SharedPrefsCommunityStorageService();
});

/// Manages social community posts, announcements, likes, and live comments,
/// updating counts immediately and persisting interactions locally.
class CommunityFeedNotifier extends Notifier<List<CommunityPost>> {
  final Set<String> _likedPostIds = {};
  final Set<String> _touchedLikeIds = {};
  final Map<String, List<PostComment>> _addedCommentsByPost = {};
  final List<CommunityPost> _userPosts = [];

  @override
  List<CommunityPost> build() {
    _likedPostIds.clear();
    _touchedLikeIds.clear();
    _addedCommentsByPost.clear();
    _userPosts.clear();

    final db = ref.read(localDatabaseProvider);
    final seeded = _buildSeededPosts();
    if (db.isReady) {
      _likedPostIds.addAll(db.readLikedPostIds());
      _addedCommentsByPost.addAll(db.readAddedComments());
      _userPosts.addAll(db.readUserPosts());
      return [
        for (final post in [..._userPosts, ...seeded])
          _applyPersistedState(post),
      ];
    }

    unawaited(_hydrateInteractions());
    return seeded;
  }

  Future<void> _hydrateInteractions() async {
    final storage = ref.read(communityStorageServiceProvider);
    final persisted = await storage.load();
    if (!ref.mounted) return;

    for (final postId in persisted.likedPostIds) {
      if (!_touchedLikeIds.contains(postId)) {
        _likedPostIds.add(postId);
      }
    }

    for (final entry in persisted.addedCommentsByPost.entries) {
      final existing = _addedCommentsByPost[entry.key] ?? const <PostComment>[];
      final existingIds = existing.map((c) => c.id).toSet();
      final merged = <PostComment>[
        ...entry.value.where((c) => !existingIds.contains(c.id)),
        ...existing,
      ];
      _addedCommentsByPost[entry.key] = merged;
    }

    state = [
      for (final post in state) _applyPersistedState(post),
    ];
  }

  CommunityPost _applyPersistedState(CommunityPost post) {
    final shouldBeLiked = _likedPostIds.contains(post.id);
    final likeDelta = shouldBeLiked == post.isLiked
        ? 0
        : (shouldBeLiked ? 1 : -1);

    final existingCommentIds = post.comments.map((c) => c.id).toSet();
    final extraComments = (_addedCommentsByPost[post.id] ?? const <PostComment>[])
        .where((c) => !existingCommentIds.contains(c.id))
        .toList();

    if (likeDelta == 0 && extraComments.isEmpty) {
      return post;
    }

    return post.copyWith(
      isLiked: shouldBeLiked,
      likeCount: post.likeCount + likeDelta,
      comments: [...post.comments, ...extraComments],
    );
  }

  void toggleLike(String postId) {
    _touchedLikeIds.add(postId);
    final nowLiked = !_likedPostIds.contains(postId);
    if (nowLiked) {
      _likedPostIds.add(postId);
    } else {
      _likedPostIds.remove(postId);
    }

    state = [
      for (final post in state)
        if (post.id == postId)
          post.copyWith(
            isLiked: nowLiked,
            likeCount: post.likeCount + (nowLiked ? 1 : -1),
          )
        else
          post,
    ];

    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      unawaited(db.writeLikedPostIds(Set<String>.from(_likedPostIds)));
    }
    unawaited(
      ref.read(communityStorageServiceProvider).saveLikedPostIds(
            Set<String>.from(_likedPostIds),
          ),
    );
  }

  void addComment(String postId, String text, {String authorName = 'You'}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final newComment = PostComment(
      id: 'c_${DateTime.now().microsecondsSinceEpoch}',
      authorName: authorName,
      text: trimmed,
      createdAt: DateTime.now(),
    );

    _addedCommentsByPost.update(
      postId,
      (existing) => [...existing, newComment],
      ifAbsent: () => [newComment],
    );

    state = [
      for (final post in state)
        if (post.id == postId)
          post.copyWith(comments: [...post.comments, newComment])
        else
          post,
    ];

    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      unawaited(
        db.writeAddedComments(
          Map<String, List<PostComment>>.from(_addedCommentsByPost),
        ),
      );
    }
    unawaited(
      ref.read(communityStorageServiceProvider).saveAddedComments(
            Map<String, List<PostComment>>.from(_addedCommentsByPost),
          ),
    );
  }

  void addPost({
    required String title,
    required String body,
    required String topic,
    GardenPhoto? photo,
    Uint8List? localImageBytes,
    String authorName = 'You',
  }) {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    if (trimmedTitle.isEmpty || trimmedBody.isEmpty) return;

    final newPost = CommunityPost(
      id: 'post_${DateTime.now().microsecondsSinceEpoch}',
      type: CommunityPostType.post,
      authorName: authorName,
      authorRole: 'GREENORA Member',
      topic: topic,
      title: trimmedTitle,
      body: trimmedBody,
      createdAt: DateTime.now(),
      likeCount: 0,
      photo: localImageBytes == null ? photo : null,
      localImageBytes: localImageBytes,
    );

    _userPosts.insert(0, newPost);
    state = [newPost, ...state];

    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      unawaited(db.writeUserPosts(List<CommunityPost>.from(_userPosts)));
    }
  }

  List<CommunityPost> _buildSeededPosts() {
    final now = DateTime.now();
    return [
      CommunityPost(
        id: 'post_1',
        type: CommunityPostType.post,
        authorName: 'Maya Lin',
        authorRole: 'Lead Steward · Westside',
        topic: 'Planting',
        title: 'Fresh Heirloom Seedlings Potted',
        body:
            'Potted up a fresh batch of heirloom seedlings over the weekend—every single leaf perked up by morning light. Happy to share a few extra trays on Saturday!',
        createdAt: now.subtract(const Duration(hours: 2)),
        likeCount: 24,
        avatarPhoto: GardenPhotos.flowers,
        photo: GardenPhotos.planting,
        comments: [
          PostComment(
            id: 'c_1',
            authorName: 'Arjun Patel',
            text: 'They look so healthy! Count me in for a basil tray.',
            createdAt: now.subtract(const Duration(minutes: 45)),
            avatarPhoto: GardenPhotos.organicGarden,
          ),
          PostComment(
            id: 'c_2',
            authorName: 'Clara Reyes',
            text: 'Love the morning light setup on that bench.',
            createdAt: now.subtract(const Duration(minutes: 18)),
            avatarPhoto: GardenPhotos.vegetables,
          ),
        ],
      ),
      CommunityPost(
        id: 'ann_1',
        type: CommunityPostType.announcement,
        authorName: 'GREENORA Studio',
        authorRole: 'Community Announcement',
        topic: 'Announcement',
        title: 'Sunday Compost Turn & Seedling Swap',
        body:
            'Weekend Compost Turn & Seedling Swap starts this Sunday at 9:30 AM at Riverfront Community Plot. Bring a labeled jar or spare cuttings to trade with neighbors!',
        createdAt: now.subtract(const Duration(hours: 5)),
        likeCount: 53,
        isPinned: true,
        avatarPhoto: GardenPhotos.community,
        photo: GardenPhotos.composting,
        comments: [
          PostComment(
            id: 'c_3',
            authorName: 'Sofia Morales',
            text: 'Bringing extra rosemary and mint cuttings for everyone!',
            createdAt: now.subtract(const Duration(hours: 3)),
            avatarPhoto: GardenPhotos.watering,
          ),
        ],
      ),
      CommunityPost(
        id: 'post_2',
        type: CommunityPostType.post,
        authorName: 'Arjun Patel',
        authorRole: 'Soil Coordinator · Oakridge',
        topic: 'Harvest',
        title: 'First Pepper Basket of the Season',
        body:
            'Morning basket pull from our raised organic beds! Sweet red peppers and crisp greens straight from the garden to the kitchen table.',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        likeCount: 41,
        avatarPhoto: GardenPhotos.organicGarden,
        photo: GardenPhotos.vegetables,
        comments: [
          PostComment(
            id: 'c_4',
            authorName: 'Priya Nair',
            text: 'That color contrast is incredible—great harvest week!',
            createdAt: now.subtract(const Duration(hours: 20)),
            avatarPhoto: GardenPhotos.flowers,
          ),
        ],
      ),
      CommunityPost(
        id: 'post_3',
        type: CommunityPostType.post,
        authorName: 'Clara Reyes',
        authorRole: 'Seed Librarian · Arts District',
        topic: 'Tips',
        title: 'Morning Watering Habit for Clay Pots',
        body:
            'Quick warm-weather watering reminder: soak the root zone early in the morning so clay pots stay cool and leaves dry cleanly in the breeze.',
        createdAt: now.subtract(const Duration(days: 2)),
        likeCount: 18,
        avatarPhoto: GardenPhotos.vegetables,
        photo: GardenPhotos.watering,
        comments: const [],
      ),
    ];
  }
}

final communityFeedProvider =
    NotifierProvider<CommunityFeedNotifier, List<CommunityPost>>(
  CommunityFeedNotifier.new,
);
