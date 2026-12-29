import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/router/app_routes.dart';
import '../core/constants/storage_keys.dart';
import '../models/app_notification.dart';
import 'database_provider.dart';

/// Manages in-app notifications with locally persisted read/unread status.
class NotificationsNotifier extends Notifier<List<AppNotification>> {
  final Set<String> _readIds = {};
  bool _touched = false;

  @override
  List<AppNotification> build() {
    _readIds.clear();
    _touched = false;

    final seeded = _seededNotifications();
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      _readIds.addAll(db.readReadNotificationIds());
      return _applyReadState(seeded);
    }

    unawaited(_hydrate());
    return seeded;
  }

  Future<void> _hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved =
          (prefs.getStringList(StorageKeys.readNotificationIds) ?? const [])
              .toSet();
      if (!ref.mounted || _touched || saved.isEmpty) return;
      _readIds.addAll(saved);
      state = _applyReadState(state);
    } catch (_) {
      // Keep UI responsive even if storage is unavailable.
    }
  }

  List<AppNotification> _applyReadState(List<AppNotification> items) {
    return [
      for (final item in items)
        item.copyWith(isRead: _readIds.contains(item.id)),
    ];
  }

  void _persist() {
    final snapshot = Set<String>.from(_readIds);
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      unawaited(db.writeReadNotificationIds(snapshot));
    }
    unawaited(_saveToPrefs(snapshot));
  }

  Future<void> _saveToPrefs(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        StorageKeys.readNotificationIds,
        ids.toList()..sort(),
      );
    } catch (_) {
      // Keep UI responsive even if storage is unavailable.
    }
  }

  void markRead(String id) {
    if (_readIds.contains(id)) return;
    _touched = true;
    _readIds.add(id);
    state = _applyReadState(state);
    _persist();
  }

  void toggleRead(String id) {
    _touched = true;
    if (_readIds.contains(id)) {
      _readIds.remove(id);
    } else {
      _readIds.add(id);
    }
    state = _applyReadState(state);
    _persist();
  }

  void markAllRead() {
    _touched = true;
    for (final item in state) {
      _readIds.add(item.id);
    }
    state = _applyReadState(state);
    _persist();
  }

  List<AppNotification> _seededNotifications() {
    return const [
      AppNotification(
        id: 'notif_ann_1',
        category: NotificationCategory.announcement,
        title: 'Sunday Compost Turn & Seedling Swap',
        body:
            'Bring labeled cuttings or spare clay pots to Riverfront Community Plot at 9:30 AM.',
        timeLabel: '2h ago',
        targetRoute: AppRoutes.community,
      ),
      AppNotification(
        id: 'notif_evt_1',
        category: NotificationCategory.event,
        title: 'Terracotta Repotting Circle is open',
        body:
            '6 spots left for Sat, May 18 at Westside Conservatory. Reserve your seat today.',
        timeLabel: '5h ago',
        targetRoute: AppRoutes.events,
      ),
      AppNotification(
        id: 'notif_rem_1',
        category: NotificationCategory.reminder,
        title: 'Water balcony herb pots',
        body:
            'Check the top 2 inches of terracotta soil this morning before warming sun arrives.',
        timeLabel: 'Today',
        targetRoute: AppRoutes.tasks,
      ),
      AppNotification(
        id: 'notif_rem_2',
        category: NotificationCategory.reminder,
        title: 'Turn outdoor compost bin',
        body:
            'Mix dry leaves toward the center to keep airflow balanced and odor-free.',
        timeLabel: 'Today',
        targetRoute: AppRoutes.tasks,
      ),
      AppNotification(
        id: 'notif_ann_2',
        category: NotificationCategory.announcement,
        title: 'New Composting guide added',
        body:
            'Explore the step-by-step checklist for odor-free backyard composting.',
        timeLabel: '1d ago',
        targetRoute: AppRoutes.learn,
      ),
      AppNotification(
        id: 'notif_evt_2',
        category: NotificationCategory.event,
        title: 'Morning Herb & Cutting Swap',
        body:
            'Join Sofia Morales next Friday at Riverfront Patio for free plant swaps.',
        timeLabel: '2d ago',
        targetRoute: AppRoutes.events,
      ),
    ];
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
  NotificationsNotifier.new,
);

/// Live unread notification count used on the Home Dashboard bell badge.
final unreadNotificationCountProvider = Provider<int>((ref) {
  final items = ref.watch(notificationsProvider);
  return items.where((n) => !n.isRead).length;
});
