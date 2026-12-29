import 'package:material_ui/material_ui.dart';

/// Category of an in-app notification item.
enum NotificationCategory {
  announcement('Announcement', Icons.campaign_outlined),
  event('Event', Icons.event_available_outlined),
  reminder('Reminder', Icons.alarm_outlined);

  const NotificationCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Immutable notification displayed inside the GREENORA notification center.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.targetRoute,
    this.isRead = false,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String body;
  final String timeLabel;
  final String targetRoute;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      category: category,
      title: title,
      body: body,
      timeLabel: timeLabel,
      targetRoute: targetRoute,
      isRead: isRead ?? this.isRead,
    );
  }
}
