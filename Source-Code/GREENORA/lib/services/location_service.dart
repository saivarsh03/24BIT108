import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Outcome of requesting the user's current device location.
enum LocationStatus {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
  unavailable,
}

/// Structured result returned by [LocationService.fetchCurrentLocation].
class LocationResult {
  const LocationResult({
    required this.status,
    this.position,
    this.message,
  });

  final LocationStatus status;
  final LatLng? position;
  final String? message;

  bool get isGranted => status == LocationStatus.granted && position != null;
}

/// Injectable abstraction around device GPS & permission checks.
abstract class LocationService {
  Future<LocationResult> fetchCurrentLocation();
  Future<bool> openAppSettings();
  double distanceKm(LatLng from, LatLng to);
}

/// Production implementation powered by `geolocator`.
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  static const Distance _distance = Distance();

  @override
  Future<LocationResult> fetchCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          status: LocationStatus.serviceDisabled,
          message:
              'Location services are turned off. Showing sample garden area.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationResult(
            status: LocationStatus.denied,
            message:
                'Location permission denied. You can still browse all sample gardens.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          status: LocationStatus.deniedForever,
          message:
              'Location permission is permanently denied. Open Settings to enable it.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return LocationResult(
        status: LocationStatus.granted,
        position: LatLng(position.latitude, position.longitude),
      );
    } catch (_) {
      return const LocationResult(
        status: LocationStatus.unavailable,
        message:
            'Current location is unavailable on this device. Showing sample area.',
      );
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  @override
  double distanceKm(LatLng from, LatLng to) {
    return _distance.as(LengthUnit.Kilometer, from, to);
  }
}
