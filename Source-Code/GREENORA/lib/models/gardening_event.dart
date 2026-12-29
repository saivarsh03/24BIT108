import '../core/constants/garden_photos.dart';

/// Immutable model representing an upcoming or completed gardening activity.
class GardeningEvent {
  const GardeningEvent({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.monthLabel,
    required this.dayLabel,
    required this.dateLabel,
    required this.timeRange,
    required this.location,
    required this.hostName,
    required this.spotsTotal,
    required this.spotsTaken,
    required this.photo,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String monthLabel;
  final String dayLabel;
  final String dateLabel;
  final String timeRange;
  final String location;
  final String hostName;
  final int spotsTotal;
  final int spotsTaken;
  final GardenPhoto photo;
  final bool isCompleted;

  int get spotsRemaining => (spotsTotal - spotsTaken).clamp(0, spotsTotal);
}
