import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/router/app_routes.dart';

import '../helpers/test_pump.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> openEvents(WidgetTester tester) async {
    appRouter.go(AppRoutes.events);
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);
  }

  tearDown(() {
    appRouter.go(AppRoutes.home);
  });

  testWidgets('separates Upcoming and Completed events with full details',
      (tester) async {
    await openEvents(tester);

    expect(find.text('Activities & Events'), findsOneWidget);
    expect(find.text('Upcoming (4)'), findsOneWidget);
    expect(find.text('Completed (2)'), findsOneWidget);

    // Upcoming tab shows upcoming event with date, time, location, description
    expect(find.text('Terracotta Repotting Circle'), findsOneWidget);
    expect(
      find.text('Sat, May 18, 2027 · 10:00 AM – 12:00 PM'),
      findsOneWidget,
    );
    expect(
      find.text('Westside Conservatory · 214 Cedarwood Ln'),
      findsOneWidget,
    );
    expect(find.text('Spring Pollinator Planting Day'), findsNothing);

    // Switch to Completed tab
    await tester.tap(find.text('Completed (2)'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));

    expect(find.text('Spring Pollinator Planting Day'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);
    expect(find.text('Terracotta Repotting Circle'), findsNothing);
  });

  testWidgets('toggles RSVP and opens Event Details sheet', (tester) async {
    await openEvents(tester);

    await tester.tap(find.text('Terracotta Repotting Circle'));
    await pumpFrames(tester);

    expect(find.text('Cancel RSVP'), findsOneWidget);
    await tester.tap(find.text('Cancel RSVP'));
    await pumpFrames(tester);
    expect(find.text('Reserve Spot'), findsOneWidget);

    await tester.tap(find.text('Reserve Spot'));
    await pumpFrames(tester);
    expect(find.text('Cancel RSVP'), findsOneWidget);
  });
}
