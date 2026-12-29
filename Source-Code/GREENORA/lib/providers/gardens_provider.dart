import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/garden_photos.dart';
import '../models/garden.dart';
import 'database_provider.dart';

/// Curated directory of GREENORA gardens using verified royalty-free photos.
final gardensProvider = Provider<List<Garden>>((ref) {
  return const [
    Garden(
      id: 'garden_clay_sage',
      name: 'Clay & Sage Courtyard',
      location: 'Westside Conservatory · 1.4 km',
      address: '214 Cedarwood Lane, Westside District',
      latitude: 37.7749,
      longitude: -122.4194,
      description:
          'Sunlit organic courtyard featuring raised cedar beds, heirloom herbs, and weekend potting tables designed for calm community growing.',
      category: GardenCategory.organic,
      memberCount: 142,
      rating: 4.9,
      distanceKm: 1.4,
      photo: GardenPhotos.organicGarden,
      galleryPhotos: [
        GardenPhotos.organicGarden,
        GardenPhotos.planting,
        GardenPhotos.watering,
        GardenPhotos.vegetables,
      ],
      highlights: ['Raised Beds', 'Tool Library', 'Seed Swap'],
      facilities: [
        GardenFacility(label: 'Tool Shed', icon: Icons.handyman_outlined),
        GardenFacility(label: 'Rainwater Tap', icon: Icons.water_drop_outlined),
        GardenFacility(label: 'Compost Bays', icon: Icons.recycling_rounded),
        GardenFacility(label: 'Shaded Bench', icon: Icons.chair_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Weekend Bed Tending',
          schedule: 'Saturdays · 9:30 AM',
          icon: Icons.eco_outlined,
        ),
        GardenActivity(
          title: 'Terracotta Potting Table',
          schedule: 'Sundays · 11:00 AM',
          icon: Icons.spa_outlined,
        ),
        GardenActivity(
          title: 'Organic Pest Care Clinic',
          schedule: '1st Wednesday · 6:00 PM',
          icon: Icons.menu_book_outlined,
        ),
      ],
      members: [
        GardenMember(name: 'Maya Lin', role: 'Lead Steward'),
        GardenMember(name: 'Arjun Patel', role: 'Soil Coordinator'),
        GardenMember(name: 'Clara Reyes', role: 'Seed Librarian'),
        GardenMember(name: 'Theo Brooks', role: 'Member'),
      ],
      meetingSchedule: 'Saturdays · 9:30 AM – 12:00 PM',
    ),
    Garden(
      id: 'garden_plum_blossom',
      name: 'Plum Blossom Rooftop',
      location: 'Arts District · 2.8 km',
      address: '88 Mercer Loft Terrace, Arts District',
      latitude: 37.7812,
      longitude: -122.4048,
      description:
          'Elevated pollinator haven lined with fragrant lavender, dusty peach blooms, and honeybee corners above the city skyline.',
      category: GardenCategory.flowers,
      memberCount: 98,
      rating: 4.8,
      distanceKm: 2.8,
      photo: GardenPhotos.flowers,
      galleryPhotos: [
        GardenPhotos.flowers,
        GardenPhotos.watering,
        GardenPhotos.planting,
        GardenPhotos.community,
      ],
      highlights: ['Pollinator Safe', 'Rooftop Views', 'Cut Flowers'],
      facilities: [
        GardenFacility(label: 'Elevator Access', icon: Icons.accessible_rounded),
        GardenFacility(label: 'Drip Irrigation', icon: Icons.water_outlined),
        GardenFacility(label: 'Bouquet Station', icon: Icons.local_florist_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Lavender Pruning Morning',
          schedule: 'Sundays · 10:00 AM',
          icon: Icons.content_cut_outlined,
        ),
        GardenActivity(
          title: 'Golden Hour Sketch & Sip',
          schedule: 'Fridays · 5:30 PM',
          icon: Icons.palette_outlined,
        ),
      ],
      members: [
        GardenMember(name: 'Nadia Hassan', role: 'Floral Curator'),
        GardenMember(name: 'Samira Kim', role: 'Beekeeper'),
        GardenMember(name: 'Lucas Meyer', role: 'Member'),
      ],
      meetingSchedule: 'Sundays · 10:00 AM – 11:30 AM',
    ),
    Garden(
      id: 'garden_heirloom_patch',
      name: 'Heirloom Harvest Patch',
      location: 'Oakridge Commons · 1.9 km',
      address: '45 Oakridge Avenue, Commons Park',
      latitude: 37.7685,
      longitude: -122.4290,
      description:
          'Neighborhood vegetable collective sharing beds of peppers, tomatoes, greens, and seasonal crops grown completely without synthetic sprays.',
      category: GardenCategory.vegetables,
      memberCount: 176,
      rating: 4.7,
      distanceKm: 1.9,
      photo: GardenPhotos.vegetables,
      galleryPhotos: [
        GardenPhotos.vegetables,
        GardenPhotos.organicGarden,
        GardenPhotos.composting,
        GardenPhotos.community,
      ],
      highlights: ['Organic Produce', 'Harvest Share', 'Beginner Friendly'],
      facilities: [
        GardenFacility(label: 'Wash Station', icon: Icons.wash_outlined),
        GardenFacility(label: 'Shared Crates', icon: Icons.inventory_2_outlined),
        GardenFacility(label: 'Greenhouse Frame', icon: Icons.roofing_outlined),
        GardenFacility(label: 'Restroom Access', icon: Icons.wc_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Midweek Harvest Share',
          schedule: 'Wednesdays · 5:30 PM',
          icon: Icons.shopping_basket_outlined,
        ),
        GardenActivity(
          title: 'Companion Planting Walk',
          schedule: 'Saturdays · 10:30 AM',
          icon: Icons.directions_walk_rounded,
        ),
      ],
      members: [
        GardenMember(name: 'Priya Nair', role: 'Harvest Lead'),
        GardenMember(name: 'Devon Shaw', role: 'Plot Organizer'),
        GardenMember(name: 'Hannah Cole', role: 'Member'),
        GardenMember(name: 'Omar Farid', role: 'Member'),
      ],
      meetingSchedule: 'Wednesdays · 5:30 PM – 7:00 PM',
    ),
    Garden(
      id: 'garden_walled_compost',
      name: 'Walled Compost Collective',
      location: 'Old Mill Lane · 4.1 km',
      address: '19 Old Mill Lane, North Courtyard',
      latitude: 37.7910,
      longitude: -122.4112,
      description:
          'Hands-on community soil studio turning local leaves and kitchen greens into nutrient-rich compost for neighborhood growers.',
      category: GardenCategory.composting,
      memberCount: 64,
      rating: 4.9,
      distanceKm: 4.1,
      photo: GardenPhotos.composting,
      galleryPhotos: [
        GardenPhotos.composting,
        GardenPhotos.organicGarden,
        GardenPhotos.planting,
      ],
      highlights: ['Soil Lab', 'Drop-off Bins', 'Workshops'],
      facilities: [
        GardenFacility(label: '3-Bay Compost', icon: Icons.recycling_rounded),
        GardenFacility(label: 'Sifting Screens', icon: Icons.filter_alt_outlined),
        GardenFacility(label: 'Drop-off Scale', icon: Icons.scale_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Bin Turning & Aeration',
          schedule: 'Fridays · 4:00 PM',
          icon: Icons.refresh_rounded,
        ),
        GardenActivity(
          title: 'Finished Soil Pickup',
          schedule: 'Saturdays · 8:30 AM',
          icon: Icons.landscape_outlined,
        ),
      ],
      members: [
        GardenMember(name: 'Elena Gomez', role: 'Master Composter'),
        GardenMember(name: 'Ben Carter', role: 'Logistics'),
        GardenMember(name: 'Riya Kapoor', role: 'Member'),
      ],
      meetingSchedule: 'Fridays · 4:00 PM – 5:30 PM',
    ),
    Garden(
      id: 'garden_seedling_house',
      name: 'Terracotta Seedling House',
      location: 'Garden Quarter · 0.9 km',
      address: '302 Conservatory Walk, Garden Quarter',
      latitude: 37.7720,
      longitude: -122.4150,
      description:
          'Warm nursery greenhouse dedicated to propagating cuttings, starting seedlings, and clay potting rituals year-round.',
      category: GardenCategory.rooftop,
      memberCount: 118,
      rating: 4.6,
      distanceKm: 0.9,
      photo: GardenPhotos.planting,
      galleryPhotos: [
        GardenPhotos.planting,
        GardenPhotos.watering,
        GardenPhotos.flowers,
      ],
      highlights: ['Greenhouse', 'Clay Pots', 'Propagation Bar'],
      facilities: [
        GardenFacility(label: 'Heated Benches', icon: Icons.wb_sunny_outlined),
        GardenFacility(label: 'Potting Soil Bar', icon: Icons.layers_outlined),
        GardenFacility(label: 'Terracotta Wall', icon: Icons.yard_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Node Propagation Lab',
          schedule: 'Tuesdays · 6:00 PM',
          icon: Icons.science_outlined,
        ),
        GardenActivity(
          title: 'Seed Tray Starting',
          schedule: 'Saturdays · 1:00 PM',
          icon: Icons.grass_outlined,
        ),
      ],
      members: [
        GardenMember(name: 'Mina Park', role: 'Nursery Host'),
        GardenMember(name: 'Jonas Lind', role: 'Propagator'),
        GardenMember(name: 'Zara Ali', role: 'Member'),
      ],
      meetingSchedule: 'Tuesdays · 6:00 PM – 7:30 PM',
    ),
    Garden(
      id: 'garden_morning_dew',
      name: 'Morning Dew Terrace',
      location: 'Highland Terrace · 3.3 km',
      address: '71 Highland Terrace, East Slope',
      latitude: 37.7640,
      longitude: -122.3998,
      description:
          'Calm sunlit growing space focused on mindful watering habits, rainwater capture, and drought-hardy ornamental beds.',
      category: GardenCategory.organic,
      memberCount: 83,
      rating: 4.8,
      distanceKm: 3.3,
      photo: GardenPhotos.watering,
      galleryPhotos: [
        GardenPhotos.watering,
        GardenPhotos.organicGarden,
        GardenPhotos.flowers,
      ],
      highlights: ['Rainwater Capture', 'Drip System', 'Quiet Space'],
      facilities: [
        GardenFacility(label: 'Cistern Tank', icon: Icons.water_drop_outlined),
        GardenFacility(label: 'Quiet Seating', icon: Icons.weekend_outlined),
        GardenFacility(label: 'Shade Pergola', icon: Icons.deck_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Dawn Watering Walk',
          schedule: 'Thursdays · 8:00 AM',
          icon: Icons.wb_twilight_outlined,
        ),
        GardenActivity(
          title: 'Drip Line Maintenance',
          schedule: '2nd Sunday · 9:00 AM',
          icon: Icons.build_outlined,
        ),
      ],
      members: [
        GardenMember(name: 'Grace Okafor', role: 'Water Steward'),
        GardenMember(name: 'Noah Patel', role: 'Member'),
      ],
      meetingSchedule: 'Thursdays · 8:00 AM – 9:30 AM',
      isOpenToday: false,
    ),
    Garden(
      id: 'garden_riverfront_commons',
      name: 'Riverfront Community Plot',
      location: 'Riverfront Market · 3.6 km',
      address: '510 Riverfront Promenade, Pier 4',
      latitude: 37.7865,
      longitude: -122.3932,
      description:
          'Vibrant neighborhood plot hosting Sunday seedling swaps, open garden mornings, and welcoming family-friendly workshops.',
      category: GardenCategory.community,
      memberCount: 215,
      rating: 4.9,
      distanceKm: 3.6,
      photo: GardenPhotos.community,
      galleryPhotos: [
        GardenPhotos.community,
        GardenPhotos.vegetables,
        GardenPhotos.organicGarden,
        GardenPhotos.composting,
      ],
      highlights: ['Family Friendly', 'Swap Days', 'Wheelchair Access'],
      facilities: [
        GardenFacility(label: 'Accessible Paths', icon: Icons.accessible_rounded),
        GardenFacility(label: 'Kids Plot', icon: Icons.child_care_outlined),
        GardenFacility(label: 'Picnic Tables', icon: Icons.table_restaurant_outlined),
        GardenFacility(label: 'Bike Racks', icon: Icons.pedal_bike_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Sunday Seedling Swap',
          schedule: 'Sundays · 9:00 AM',
          icon: Icons.swap_horiz_rounded,
        ),
        GardenActivity(
          title: 'Family Garden Hour',
          schedule: 'Saturdays · 3:00 PM',
          icon: Icons.groups_outlined,
        ),
      ],
      members: [
        GardenMember(name: 'Sofia Morales', role: 'Community Lead'),
        GardenMember(name: 'David Chen', role: 'Workshop Host'),
        GardenMember(name: 'Leila Mansour', role: 'Volunteer'),
        GardenMember(name: 'Ethan Brooks', role: 'Member'),
      ],
      meetingSchedule: 'Sundays · 9:00 AM – 12:30 PM',
    ),
  ];
});

/// Tracks garden IDs marked as favorite across Explore and Garden Details.
/// Persists offline-first to Hive CE when initialized.
class FavoriteGardensNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      return db.readFavoriteGardenIds();
    }
    return {};
  }

  void toggle(String gardenId) {
    final next = {...state};
    if (next.contains(gardenId)) {
      next.remove(gardenId);
    } else {
      next.add(gardenId);
    }
    state = next;
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      db.writeFavoriteGardenIds(next);
    }
  }
}

final favoriteGardenIdsProvider =
    NotifierProvider<FavoriteGardensNotifier, Set<String>>(
  FavoriteGardensNotifier.new,
);

/// Tracks garden IDs the user has joined, updating displayed member counts live
/// and persisting offline-first to Hive CE when initialized.
class JoinedGardensNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      final gardens = ref.read(gardensProvider);
      db.cacheGardenNames({for (final g in gardens) g.id: g.name});
      return db.readJoinedGardenIds();
    }
    return {};
  }

  void toggle(String gardenId) {
    final next = {...state};
    if (next.contains(gardenId)) {
      next.remove(gardenId);
    } else {
      next.add(gardenId);
    }
    state = next;
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      db.writeJoinedGardenIds(next);
    }
  }
}

final joinedGardenIdsProvider =
    NotifierProvider<JoinedGardensNotifier, Set<String>>(
  JoinedGardensNotifier.new,
);
