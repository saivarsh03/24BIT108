import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/providers/location_provider.dart';
import 'package:greenora/services/location_service.dart';
import 'package:latlong2/latlong.dart';

import '../helpers/test_pump.dart';

class _FakeLocationService implements LocationService {
  const _FakeLocationService(this.result);

  final LocationResult result;

  @override
  Future<LocationResult> fetchCurrentLocation() async => result;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  double distanceKm(LatLng from, LatLng to) {
    return const Distance().as(LengthUnit.Kilometer, from, to);
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> openMap(
    WidgetTester tester, {
    LocationResult? locationResult,
  }) async {
    appRouter.go(AppRoutes.gardensMap);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (locationResult != null)
            locationServiceProvider.overrideWithValue(
              _FakeLocationService(locationResult),
            ),
        ],
        child: const GreenoraApp(),
      ),
    );
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));
  }

  tearDown(() {
    appRouter.go(AppRoutes.home);
  });

  testWidgets('renders OSM FlutterMap, labelled sample coords, and zoom controls',
      (tester) async {
    await openMap(tester);

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(
      find.text('Labelled sample coordinates · OpenStreetMap'),
      findsOneWidget,
    );
    expect(find.text('Clay & Sage Courtyard'), findsOneWidget);
    expect(find.text('Sample: 37.7749, -122.4194'), findsOneWidget);

    await tester.tap(find.byTooltip('Zoom in'));
    await pumpFrames(tester);
    await tester.tap(find.byTooltip('Zoom out'));
    await pumpFrames(tester);
    await tester.tap(find.byTooltip('Fit all gardens'));
    await pumpFrames(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('selects marker, toggles list view, and opens garden details',
      (tester) async {
    await openMap(tester);

    // Tap another marker label
    await tester.tap(find.text('Plum Blossom').first);
    await pumpFrames(tester);
    expect(find.text('Plum Blossom Rooftop'), findsOneWidget);

    // Toggle to offline list view
    await tester.tap(find.byTooltip('Show list view'));
    await pumpFrames(tester);
    expect(find.text('Heirloom Harvest Patch'), findsOneWidget);
    expect(find.text('Sample: 37.7685, -122.4290'), findsOneWidget);

    // Back to map and navigate into details
    await tester.tap(find.byTooltip('Show map view'));
    await pumpFrames(tester);
    await tester.tap(find.text('View Details'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));
    expect(find.text('88 Mercer Loft Terrace, Arts District'), findsWidgets);
  });

  testWidgets('handles granted current location cleanly', (tester) async {
    await openMap(
      tester,
      locationResult: const LocationResult(
        status: LocationStatus.granted,
        position: LatLng(37.7750, -122.4190),
      ),
    );

    await tester.tap(find.byTooltip('Use current location'));
    await pumpFrames(tester);
    expect(find.textContaining('km away'), findsOneWidget);
  });

  testWidgets('handles denied and deniedForever permissions gracefully',
      (tester) async {
    await openMap(
      tester,
      locationResult: const LocationResult(
        status: LocationStatus.denied,
        message:
            'Location permission denied. You can still browse all sample gardens.',
      ),
    );

    await tester.tap(find.byTooltip('Use current location'));
    await pumpFrames(tester);
    expect(
      find.text(
        'Location permission denied. You can still browse all sample gardens.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Dismiss location message'));
    await pumpFrames(tester);
    expect(
      find.text(
        'Location permission denied. You can still browse all sample gardens.',
      ),
      findsNothing,
    );
  });

  testWidgets('shows Settings CTA when permission is permanently denied',
      (tester) async {
    await openMap(
      tester,
      locationResult: const LocationResult(
        status: LocationStatus.deniedForever,
        message: 'Location permission is permanently denied.',
      ),
    );

    await tester.tap(find.byTooltip('Use current location'));
    await pumpFrames(tester);
    expect(find.text('Settings'), findsOneWidget);
  });
}
