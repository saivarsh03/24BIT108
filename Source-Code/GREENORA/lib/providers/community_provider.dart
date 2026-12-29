import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/garden_photos.dart';
import '../models/community_post.dart';

/// Manages social community posts, announcements, likes, and live comments.
class CommunityFeedNotifier extends Notifier<List<CommunityPost>> {
  @override
  List<CommunityPost> build() {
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

  void toggleLike(String postId) {
    state = [
      for (final post in state)
        if (post.id == postId)
          post.copyWith(
            isLiked: !post.isLiked,
            likeCount: post.likeCount + (post.isLiked ? -1 : 1),
          )
        else
          post,
    ];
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

    state = [
      for (final post in state)
        if (post.id == postId)
          post.copyWith(comments: [...post.comments, newComment])
        else
          post,
    ];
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

    state = [newPost, ...state];
  }
}

final communityFeedProvider =
    NotifierProvider<CommunityFeedNotifier, List<CommunityPost>>(
  CommunityFeedNotifier.new,
);
