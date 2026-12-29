import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_pump.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Finder homeScrollable() => find
      .descendant(
        of: find.byKey(const PageStorageKey<String>('home_scroll')),
        matching: find.byType(Scrollable),
      )
      .first;

  testWidgets('renders all Home Dashboard sections cleanly', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: GreenoraApp()),
    );
    await pumpFrames(tester);

    expect(find.text('Welcome to GREENORA'), findsOneWidget);
    expect(find.text('Grow calm spaces\nrooted in nature.'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Garden Snapshot'),
      200,
      scrollable: homeScrollable(),
    );
    expect(find.text('Garden Snapshot'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Featured Gardens'),
      200,
      scrollable: homeScrollable(),
    );
    expect(find.text('Featured Gardens'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Upcoming Events'),
      200,
      scrollable: homeScrollable(),
    );
    expect(find.text('Upcoming Events'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Announcements'),
      200,
      scrollable: homeScrollable(),
    );
    expect(find.text('Announcements'), findsOneWidget);
  });

  testWidgets('filters dashboard items via search bar', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: GreenoraApp()),
    );
    await pumpFrames(tester);

    await tester.enterText(find.byType(TextField), 'Rooftop');
    await pumpFrames(tester);

    expect(find.text('Plum Blossom Rooftop'), findsOneWidget);
    expect(find.text('Clay & Sage Courtyard'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await pumpFrames(tester);

    await tester.scrollUntilVisible(
      find.text('Garden Snapshot'),
      200,
      scrollable: homeScrollable(),
    );
    expect(find.text('Garden Snapshot'), findsOneWidget);
  });

  testWidgets('toggles event RSVP and dismisses announcements', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: GreenoraApp()),
    );
    await pumpFrames(tester);

    await tester.scrollUntilVisible(
      find.text('Morning Herb & Cutting Swap'),
      250,
      scrollable: homeScrollable(),
    );
    final rsvpButton = find.widgetWithText(ElevatedButton, 'RSVP').first;
    await tester.ensureVisible(rsvpButton);
    await pumpFrames(tester);
    expect(find.text('Seat reserved'), findsNothing);
    await tester.tap(rsvpButton);
    await pumpFrames(tester);
    expect(find.text('Seat reserved'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Warm-weather watering shift'),
      250,
      scrollable: homeScrollable(),
    );
    final dismissButton = find.byTooltip('Dismiss announcement').first;
    await tester.ensureVisible(dismissButton);
    await pumpFrames(tester);
    await tester.tap(dismissButton);
    await pumpFrames(tester);
    expect(find.text('Warm-weather watering shift'), findsNothing);
  });

  testWidgets('adapts layout cleanly on tablet width without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const ProviderScope(child: GreenoraApp()),
    );
    await pumpFrames(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Featured Gardens'), findsOneWidget);
  });

  testWidgets('tapping featured garden opens its real GardenDetailScreen',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: GreenoraApp()),
    );
    await pumpFrames(tester);

    await tester.scrollUntilVisible(
      find.text('Clay & Sage Courtyard'),
      250,
      scrollable: homeScrollable(),
    );
    await tester.tap(find.text('Clay & Sage Courtyard'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));

    expect(find.text('Join Garden'), findsOneWidget);
    expect(find.text('214 Cedarwood Lane, Westside District'), findsWidgets);
  });
}
