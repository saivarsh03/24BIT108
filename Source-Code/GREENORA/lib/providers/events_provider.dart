import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/garden_photos.dart';
import '../models/gardening_event.dart';
import '../services/events_storage_service.dart';
import 'database_provider.dart';

/// Injectable storage provider for registered event persistence.
final eventsStorageServiceProvider = Provider<EventsStorageService>((ref) {
  return const SharedPrefsEventsStorageService();
});

/// Curated list of upcoming and completed gardening events & workshops.
final gardeningEventsProvider = Provider<List<GardeningEvent>>((ref) {
  return const [
    GardeningEvent(
      id: 'evt_1',
      title: 'Terracotta Repotting Circle',
      category: 'Planting',
      description:
          'Bring a root-bound houseplant and learn gentle unpotting, breathable clay selection, and fresh soil blending with local stewards.',
      monthLabel: 'May',
      dayLabel: '18',
      dateLabel: 'Sat, May 18, 2027',
      timeRange: '10:00 AM – 12:00 PM',
      location: 'Westside Conservatory · 214 Cedarwood Ln',
      hostName: 'Maya Lin',
      spotsTotal: 20,
      spotsTaken: 14,
      photo: GardenPhotos.planting,
    ),
    GardeningEvent(
      id: 'evt_2',
      title: 'Morning Herb & Cutting Swap',
      category: 'Community',
      description:
          'Trade rooted basil, rosemary, pothos cuttings, and spare clay pots with neighboring growers over warm herbal tea.',
      monthLabel: 'May',
      dayLabel: '24',
      dateLabel: 'Fri, May 24, 2027',
      timeRange: '9:30 AM – 11:30 AM',
      location: 'Riverfront Patio · 510 Riverfront Promenade',
      hostName: 'Sofia Morales',
      spotsTotal: 30,
      spotsTaken: 19,
      photo: GardenPhotos.community,
    ),
    GardeningEvent(
      id: 'evt_3',
      title: 'Organic Soil & Compost Lab',
      category: 'Composting',
      description:
          'Hands-on walkthrough balancing brown leaves and kitchen greens, troubleshooting bin airflow, and sifting dark living compost.',
      monthLabel: 'Jun',
      dayLabel: '02',
      dateLabel: 'Tue, Jun 02, 2027',
      timeRange: '4:00 PM – 5:30 PM',
      location: 'Old Mill Courtyard · 19 Old Mill Ln',
      hostName: 'Elena Gomez',
      spotsTotal: 16,
      spotsTaken: 12,
      photo: GardenPhotos.composting,
    ),
    GardeningEvent(
      id: 'evt_4',
      title: 'Dawn Watering & Rainwater Walk',
      category: 'Watering',
      description:
          'Discover deep root-zone soaking rhythms, cistern capture tips, and simple terracotta watering habits before the summer heat.',
      monthLabel: 'Jun',
      dayLabel: '09',
      dateLabel: 'Tue, Jun 09, 2027',
      timeRange: '8:00 AM – 9:30 AM',
      location: 'Highland Terrace · 71 Highland Terrace',
      hostName: 'Grace Okafor',
      spotsTotal: 18,
      spotsTaken: 9,
      photo: GardenPhotos.watering,
    ),
    GardeningEvent(
      id: 'evt_past_1',
      title: 'Spring Pollinator Planting Day',
      category: 'Flowers',
      description:
          'Neighbors planted 60 lavender and perennial starts along the sunlit rooftop strip to welcome bees and butterflies all season.',
      monthLabel: 'Mar',
      dayLabel: '22',
      dateLabel: 'Sun, Mar 22, 2026',
      timeRange: '10:00 AM – 1:00 PM',
      location: 'Arts District Rooftop · 88 Mercer Loft',
      hostName: 'Nadia Hassan',
      spotsTotal: 25,
      spotsTaken: 25,
      photo: GardenPhotos.flowers,
      isCompleted: true,
    ),
    GardeningEvent(
      id: 'evt_past_2',
      title: 'Heirloom Harvest Tasting Night',
      category: 'Harvest',
      description:
          'Celebrated the season’s organic vegetable pull with fresh pepper salads, seed-saving envelopes, and raised-bed planning notes.',
      monthLabel: 'Feb',
      dayLabel: '14',
      dateLabel: 'Sat, Feb 14, 2026',
      timeRange: '5:00 PM – 7:00 PM',
      location: 'Oakridge Commons · 45 Oakridge Ave',
      hostName: 'Priya Nair',
      spotsTotal: 24,
      spotsTaken: 22,
      photo: GardenPhotos.vegetables,
      isCompleted: true,
    ),
  ];
});

/// Tracks registered upcoming event IDs with local `SharedPreferences` persistence.
class RsvpEventsNotifier extends Notifier<Set<String>> {
  bool _touched = false;

  @override
  Set<String> build() {
    _touched = false;
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      return db.readRegisteredEventIds();
    }
    unawaited(_hydrate());
    return {};
  }

  Future<void> _hydrate() async {
    final saved =
        await ref.read(eventsStorageServiceProvider).loadRegisteredEventIds();
    if (!ref.mounted || _touched) return;
    if (saved.isNotEmpty) {
      state = saved;
    }
  }

  void register(String eventId) {
    _touched = true;
    final next = {...state, eventId};
    state = next;
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      unawaited(db.writeRegisteredEventIds(next));
    }
    unawaited(
      ref.read(eventsStorageServiceProvider).saveRegisteredEventIds(next),
    );
  }

  void cancel(String eventId) {
    _touched = true;
    final next = {...state}..remove(eventId);
    state = next;
    final db = ref.read(localDatabaseProvider);
    if (db.isReady) {
      unawaited(db.writeRegisteredEventIds(next));
    }
    unawaited(
      ref.read(eventsStorageServiceProvider).saveRegisteredEventIds(next),
    );
  }

  void toggle(String eventId) {
    if (state.contains(eventId)) {
      cancel(eventId);
    } else {
      register(eventId);
    }
  }
}

final rsvpEventIdsProvider =
    NotifierProvider<RsvpEventsNotifier, Set<String>>(
  RsvpEventsNotifier.new,
);
