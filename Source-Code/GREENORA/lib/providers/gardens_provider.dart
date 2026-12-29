import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/garden_photos.dart';
import '../models/garden.dart';

/// Curated directory of GREENORA gardens using verified royalty-free photos.
final gardensProvider = Provider<List<Garden>>((ref) {
  return const [
    Garden(
      id: 'garden_clay_sage',
      name: 'Clay & Sage Courtyard',
      location: 'Westside Conservatory · 1.4 km',
      description:
          'Sunlit organic courtyard featuring raised cedar beds, heirloom herbs, and weekend potting tables.',
      category: GardenCategory.organic,
      memberCount: 142,
      rating: 4.9,
      distanceKm: 1.4,
      photo: GardenPhotos.organicGarden,
      highlights: ['Raised Beds', 'Tool Library', 'Seed Swap'],
      meetingSchedule: 'Saturdays · 9:30 AM – 12:00 PM',
    ),
    Garden(
      id: 'garden_plum_blossom',
      name: 'Plum Blossom Rooftop',
      location: 'Arts District · 2.8 km',
      description:
          'Elevated pollinator haven lined with fragrant lavender, dusty peach blooms, and honeybee corners.',
      category: GardenCategory.flowers,
      memberCount: 98,
      rating: 4.8,
      distanceKm: 2.8,
      photo: GardenPhotos.flowers,
      highlights: ['Pollinator Safe', 'Rooftop Views', 'Cut Flowers'],
      meetingSchedule: 'Sundays · 10:00 AM – 11:30 AM',
    ),
    Garden(
      id: 'garden_heirloom_patch',
      name: 'Heirloom Harvest Patch',
      location: 'Oakridge Commons · 1.9 km',
      description:
          'Neighborhood vegetable collective sharing beds of peppers, tomatoes, greens, and seasonal crops.',
      category: GardenCategory.vegetables,
      memberCount: 176,
      rating: 4.7,
      distanceKm: 1.9,
      photo: GardenPhotos.vegetables,
      highlights: ['Organic Produce', 'Harvest Share', 'Beginner Friendly'],
      meetingSchedule: 'Wednesdays · 5:30 PM – 7:00 PM',
    ),
    Garden(
      id: 'garden_walled_compost',
      name: 'Walled Compost Collective',
      location: 'Old Mill Lane · 4.1 km',
      description:
          'Hands-on community soil studio turning local leaves and kitchen greens into nutrient-rich compost.',
      category: GardenCategory.composting,
      memberCount: 64,
      rating: 4.9,
      distanceKm: 4.1,
      photo: GardenPhotos.composting,
      highlights: ['Soil Lab', 'Drop-off Bins', 'Workshops'],
      meetingSchedule: 'Fridays · 4:00 PM – 5:30 PM',
    ),
    Garden(
      id: 'garden_seedling_house',
      name: 'Terracotta Seedling House',
      location: 'Garden Quarter · 0.9 km',
      description:
          'Warm nursery greenhouse dedicated to propagating cuttings, starting seedlings, and clay potting rituals.',
      category: GardenCategory.rooftop,
      memberCount: 118,
      rating: 4.6,
      distanceKm: 0.9,
      photo: GardenPhotos.planting,
      highlights: ['Greenhouse', 'Clay Pots', 'Propagation Bar'],
      meetingSchedule: 'Tuesdays · 6:00 PM – 7:30 PM',
    ),
    Garden(
      id: 'garden_morning_dew',
      name: 'Morning Dew Terrace',
      location: 'Highland Terrace · 3.3 km',
      description:
          'Calm sunlit growing space focused on mindful watering habits, rainwater capture, and drought-hardy beds.',
      category: GardenCategory.organic,
      memberCount: 83,
      rating: 4.8,
      distanceKm: 3.3,
      photo: GardenPhotos.watering,
      highlights: ['Rainwater Capture', 'Drip System', 'Quiet Space'],
      meetingSchedule: 'Thursdays · 8:00 AM – 9:30 AM',
      isOpenToday: false,
    ),
    Garden(
      id: 'garden_riverfront_commons',
      name: 'Riverfront Community Plot',
      location: 'Riverfront Market · 3.6 km',
      description:
          'Vibrant neighborhood plot hosting Sunday seedling swaps, open garden mornings, and family workshops.',
      category: GardenCategory.community,
      memberCount: 215,
      rating: 4.9,
      distanceKm: 3.6,
      photo: GardenPhotos.community,
      highlights: ['Family Friendly', 'Swap Days', 'Wheelchair Access'],
      meetingSchedule: 'Sundays · 9:00 AM – 12:30 PM',
    ),
  ];
});

/// Tracks garden IDs marked as favorite across Explore and Garden Details.
class FavoriteGardensNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggle(String gardenId) {
    if (state.contains(gardenId)) {
      state = {...state}..remove(gardenId);
    } else {
      state = {...state, gardenId};
    }
  }
}

final favoriteGardenIdsProvider =
    NotifierProvider<FavoriteGardensNotifier, Set<String>>(
  FavoriteGardensNotifier.new,
);

/// Tracks garden IDs the user has joined, updating displayed member counts live.
class JoinedGardensNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggle(String gardenId) {
    if (state.contains(gardenId)) {
      state = {...state}..remove(gardenId);
    } else {
      state = {...state, gardenId};
    }
  }
}

final joinedGardenIdsProvider =
    NotifierProvider<JoinedGardensNotifier, Set<String>>(
  JoinedGardensNotifier.new,
);
