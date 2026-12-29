import 'dart:convert';
import 'dart:typed_data';

/// Immutable locally persisted profile model for GREENORA.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.bio,
    required this.location,
    required this.email,
    this.avatarBytes,
  });

  final String name;
  final String bio;
  final String location;
  final String email;
  final Uint8List? avatarBytes;

  static const UserProfile initial = UserProfile(
    name: 'GREENORA Member',
    bio: 'Growing calm balcony herbs, clay planters, and neighborhood greens.',
    location: 'Westside District',
    email: 'grower@greenora.app',
  );

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'G';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? bio,
    String? location,
    String? email,
    Uint8List? avatarBytes,
    bool clearAvatar = false,
  }) {
    return UserProfile(
      name: name ?? this.name,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      email: email ?? this.email,
      avatarBytes: clearAvatar ? null : (avatarBytes ?? this.avatarBytes),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'bio': bio,
        'location': location,
        'email': email,
        if (avatarBytes != null) 'avatarBase64': base64Encode(avatarBytes!),
      };

  static UserProfile? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final name = raw['name'];
    final bio = raw['bio'];
    final location = raw['location'];
    final email = raw['email'];
    if (name is! String ||
        bio is! String ||
        location is! String ||
        email is! String) {
      return null;
    }

    Uint8List? avatarBytes;
    final encodedAvatar = raw['avatarBase64'];
    if (encodedAvatar is String && encodedAvatar.isNotEmpty) {
      try {
        avatarBytes = base64Decode(encodedAvatar);
      } catch (_) {
        avatarBytes = null;
      }
    }

    return UserProfile(
      name: name,
      bio: bio,
      location: location,
      email: email,
      avatarBytes: avatarBytes,
    );
  }
}
