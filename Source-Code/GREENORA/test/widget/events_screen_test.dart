import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/router/app_routes.dart';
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

  Future<void> openEvents(WidgetTester tester) async {
    appRouter.go(AppRoutes.events);
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);
  }

  tearDown(() {
    appRouter.go(AppRoutes.home);
  });

  testWidgets('separates Upcoming, Registered, and Completed events',
      (tester) async {
    await openEvents(tester);

    expect(find.text('Activities & Events'), findsOneWidget);
    expect(find.text('Upcoming (4)'), findsOneWidget);
    expect(find.text('Registered (0)'), findsOneWidget);
    expect(find.text('Completed (2)'), findsOneWidget);

    // Upcoming tab shows details
    expect(find.text('Terracotta Repotting Circle'), findsOneWidget);
    expect(
      find.text('Sat, May 18, 2027 · 10:00 AM – 12:00 PM'),
      findsOneWidget,
    );
    expect(
      find.text('Westside Conservatory · 214 Cedarwood Ln'),
      findsOneWidget,
    );

    // Switch to Completed tab
    await tester.tap(find.text('Completed (2)'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));
    expect(find.text('Spring Pollinator Planting Day'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);
  });

  testWidgets(
      'confirms registration, displays in Registered tab, persists, and cancels',
      (tester) async {
    await openEvents(tester);

    // Register via card button -> confirmation dialog
    await tester.tap(find.text('Register').first);
    await pumpFrames(tester);
    expect(find.text('Confirm Registration'), findsOneWidget);

    await tester.tap(find.text('Confirm'));
    await pumpFrames(tester);
    expect(find.text('Registered (1)'), findsOneWidget);

    // Switch to Registered tab and verify display
    await tester.tap(find.text('Registered (1)'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));
    expect(find.text('Terracotta Repotting Circle'), findsOneWidget);

    // Simulate full app restart with brand-new ProviderScope
    await tester.pumpWidget(const SizedBox.shrink());
    await openEvents(tester);
    expect(find.text('Registered (1)'), findsOneWidget);

    // Cancel via confirmation dialog
    await tester.tap(find.text('Registered (1)'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));
    await tester.tap(find.text('Registered').last);
    await pumpFrames(tester);
    expect(find.text('Cancel Registration?'), findsOneWidget);

    await tester.tap(find.text('Cancel Spot'));
    await pumpFrames(tester);
    expect(find.text('Registered (0)'), findsOneWidget);
    expect(find.text('No registered events yet'), findsOneWidget);
  });
}
