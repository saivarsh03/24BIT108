import 'package:material_ui/material_ui.dart';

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

/// Amenity or infrastructure available at a garden.
class GardenFacility {
  const GardenFacility({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}

/// Regular workshop, volunteer session, or activity hosted at a garden.
class GardenActivity {
  const GardenActivity({
    required this.title,
    required this.schedule,
    required this.icon,
  });

  final String title;
  final String schedule;
  final IconData icon;
}

/// Featured community member preview displayed inside Garden Details.
class GardenMember {
  const GardenMember({
    required this.name,
    required this.role,
  });

  final String name;
  final String role;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// Immutable domain model representing a community or botanical garden.
class Garden {
  const Garden({
    required this.id,
    required this.name,
    required this.location,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.category,
    required this.memberCount,
    required this.rating,
    required this.distanceKm,
    required this.photo,
    required this.galleryPhotos,
    required this.highlights,
    required this.facilities,
    required this.activities,
    required this.members,
    required this.meetingSchedule,
    this.isOpenToday = true,
  });

  final String id;
  final String name;
  final String location;
  final String address;
  final double latitude;
  final double longitude;
  final String description;
  final GardenCategory category;
  final int memberCount;
  final double rating;
  final double distanceKm;
  final GardenPhoto photo;
  final List<GardenPhoto> galleryPhotos;
  final List<String> highlights;
  final List<GardenFacility> facilities;
  final List<GardenActivity> activities;
  final List<GardenMember> members;
  final String meetingSchedule;
  final bool isOpenToday;
}
