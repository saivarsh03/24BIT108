import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/storage_keys.dart';
import '../models/user_profile.dart';
import 'database_provider.dart';

/// Manages editable user profile details & photo with local persistence.
class UserProfileNotifier extends Notifier<UserProfile> {
  bool _touched = false;

  @override
  UserProfile build() {
    _touched = false;
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      return db.readProfile() ?? UserProfile.initial;
    }
    unawaited(_hydrate());
    return UserProfile.initial;
  }

  Future<void> _hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(StorageKeys.userProfileData);
      if (raw == null || raw.isEmpty) return;
      final parsed = UserProfile.tryFromJson(jsonDecode(raw));
      if (!ref.mounted || _touched || parsed == null) return;
      state = parsed;
    } catch (_) {
      // Keep default profile if storage is unreadable.
    }
  }

  void updateProfile({
    required String name,
    required String bio,
    required String location,
    required String email,
    Uint8List? avatarBytes,
    bool clearAvatar = false,
  }) {
    _touched = true;
    final next = state.copyWith(
      name: name.trim(),
      bio: bio.trim(),
      location: location.trim(),
      email: email.trim(),
      avatarBytes: avatarBytes,
      clearAvatar: clearAvatar,
    );
    state = next;
    unawaited(_persist(next));
  }

  void updateAvatar(Uint8List? bytes) {
    _touched = true;
    final next = bytes == null
        ? state.copyWith(clearAvatar: true)
        : state.copyWith(avatarBytes: bytes);
    state = next;
    unawaited(_persist(next));
  }

  Future<void> _persist(UserProfile profile) async {
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      await db.writeProfile(profile);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        StorageKeys.userProfileData,
        jsonEncode(profile.toJson()),
      );
    } catch (_) {
      // Fail gracefully without interrupting UI flow.
    }
  }
}

final userProfileProvider = NotifierProvider<UserProfileNotifier, UserProfile>(
  UserProfileNotifier.new,
);
