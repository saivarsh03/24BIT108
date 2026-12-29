import '../core/constants/garden_photos.dart';

/// Filterable categories for exploring GREENORA gardens.
enum GardenCategory {
  organic('Organic'),
  flowers('Flowers'),
  vegetables('Vegetables'),
  community('Community'),
  composting('Composting'),
  rooftop('Rooftop');

  const GardenCategory(this.label);
  final String label;
}

/// Sort modes available in the Explore Gardens directory.
enum GardenSortOption {
  recommended('Recommended'),
  mostMembers('Most Members'),
  highestRated('Highest Rated'),
  nearest('Nearest');

  const GardenSortOption(this.label);
  final String label;
}

/// Immutable domain model representing a community or botanical garden.
class Garden {
  const Garden({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.category,
    required this.memberCount,
    required this.rating,
    required this.distanceKm,
    required this.photo,
    required this.highlights,
    required this.meetingSchedule,
    this.isOpenToday = true,
  });

  final String id;
  final String name;
  final String location;
  final String description;
  final GardenCategory category;
  final int memberCount;
  final double rating;
  final double distanceKm;
  final GardenPhoto photo;
  final List<String> highlights;
  final String meetingSchedule;
  final bool isOpenToday;
}
