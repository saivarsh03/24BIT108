import 'package:intl/intl.dart';

/// Immutable domain model representing a user-managed gardening task.
class GardeningTaskItem {
  const GardeningTaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.createdAt,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final DateTime createdAt;
  final bool isCompleted;

  bool get isOverdue {
    if (isCompleted) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return dueDay.isBefore(today);
  }

  String get formattedDueDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final diff = dueDay.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return DateFormat('MMM d, y').format(dueDate);
  }

  GardeningTaskItem copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    return GardeningTaskItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'dueDate': dueDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'isCompleted': isCompleted,
      };

  static GardeningTaskItem? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final title = raw['title'];
    final description = raw['description'];
    final dueDateRaw = raw['dueDate'];
    final createdAtRaw = raw['createdAt'];
    final isCompleted = raw['isCompleted'];

    if (id is! String ||
        title is! String ||
        description is! String ||
        dueDateRaw is! String ||
        createdAtRaw is! String) {
      return null;
    }

    final dueDate = DateTime.tryParse(dueDateRaw);
    final createdAt = DateTime.tryParse(createdAtRaw);
    if (dueDate == null || createdAt == null) return null;

    return GardeningTaskItem(
      id: id,
      title: title,
      description: description,
      dueDate: dueDate,
      createdAt: createdAt,
      isCompleted: isCompleted == true,
    );
  }
}
