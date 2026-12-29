import 'dart:typed_data';

import '../core/constants/garden_photos.dart';

/// Distinguishes standard grower posts from pinned studio announcements.
enum CommunityPostType {
  post,
  announcement,
}

/// Immutable comment attached to a [CommunityPost].
class PostComment {
  const PostComment({
    required this.id,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.avatarPhoto,
  });

  final String id;
  final String authorName;
  final String text;
  final DateTime createdAt;
  final GardenPhoto? avatarPhoto;

  String get initials {
    final parts = authorName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorName': authorName,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  static PostComment? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final authorName = raw['authorName'];
    final text = raw['text'];
    final createdAtRaw = raw['createdAt'];
    if (id is! String ||
        authorName is! String ||
        text is! String ||
        createdAtRaw is! String) {
      return null;
    }
    final parsedDate = DateTime.tryParse(createdAtRaw);
    if (parsedDate == null) return null;
    return PostComment(
      id: id,
      authorName: authorName,
      text: text,
      createdAt: parsedDate,
    );
  }
}

/// Immutable social feed entry representing a gardening post or announcement.
class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.type,
    required this.authorName,
    required this.authorRole,
    required this.topic,
    required this.body,
    required this.createdAt,
    required this.likeCount,
    this.title,
    this.avatarPhoto,
    this.photo,
    this.localImageBytes,
    this.isLiked = false,
    this.isPinned = false,
    this.comments = const [],
  });

  final String id;
  final CommunityPostType type;
  final String authorName;
  final String authorRole;
  final String topic;
  final String? title;
  final String body;
  final DateTime createdAt;
  final int likeCount;
  final GardenPhoto? avatarPhoto;
  final GardenPhoto? photo;
  final Uint8List? localImageBytes;
  final bool isLiked;
  final bool isPinned;
  final List<PostComment> comments;

  String get authorInitials {
    final parts = authorName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  CommunityPost copyWith({
    int? likeCount,
    bool? isLiked,
    List<PostComment>? comments,
  }) {
    return CommunityPost(
      id: id,
      type: type,
      authorName: authorName,
      authorRole: authorRole,
      topic: topic,
      title: title,
      body: body,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      avatarPhoto: avatarPhoto,
      photo: photo,
      localImageBytes: localImageBytes,
      isLiked: isLiked ?? this.isLiked,
      isPinned: isPinned,
      comments: comments ?? this.comments,
    );
  }
}
