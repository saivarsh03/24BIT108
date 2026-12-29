import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/location_service.dart';

/// Override in tests to simulate granted, denied, or unavailable location.
final locationServiceProvider = Provider<LocationService>((ref) {
  return const GeolocatorLocationService();
});
