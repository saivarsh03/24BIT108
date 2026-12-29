import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/app/app.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_pump.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> openExplore(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);
    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await pumpFrames(tester);
  }

  testWidgets('renders garden cards with details and filters by search/category',
      (tester) async {
    await openExplore(tester);

    expect(find.text('7 gardens'), findsOneWidget);
    expect(find.text('Clay & Sage Courtyard'), findsOneWidget);
    expect(find.text('142 members'), findsOneWidget);

    // Search
    await tester.enterText(find.byType(TextField), 'Blossom');
    await pumpFrames(tester);
    expect(find.text('1 garden'), findsOneWidget);
    expect(find.text('Plum Blossom Rooftop'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await pumpFrames(tester);
    expect(find.text('7 gardens'), findsOneWidget);

    // Category filter
    final compostChip = find.widgetWithText(FilterChip, 'Composting');
    await tester.ensureVisible(compostChip);
    await tester.tap(compostChip);
    await pumpFrames(tester);
    expect(find.text('1 garden'), findsOneWidget);
    expect(find.text('Walled Compost Collective'), findsOneWidget);
  });

  testWidgets('sorts gardens by most members', (tester) async {
    await openExplore(tester);

    await tester.tap(find.text('Sort'));
    await pumpFrames(tester);
    await tester.tap(find.text('Most Members'));
    await pumpFrames(tester);

    expect(find.text('Riverfront Community Plot'), findsOneWidget);
    expect(find.text('215 members'), findsOneWidget);
  });

  testWidgets('syncs favorites and navigates to garden details with join action',
      (tester) async {
    await openExplore(tester);

    // Favorite first garden card
    await tester.tap(
      find.byTooltip('Add Clay & Sage Courtyard to favorites'),
    );
    await pumpFrames(tester);
    expect(find.text('Favorites (1)'), findsOneWidget);

    // Filter to Favorites
    await tester.tap(find.widgetWithText(FilterChip, 'Favorites (1)'));
    await pumpFrames(tester);
    expect(find.text('1 garden'), findsOneWidget);

    // Navigate to details screen
    await tester.tap(find.text('Clay & Sage Courtyard'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));

    expect(find.text('Clay & Sage Courtyard'), findsAtLeastNWidgets(1));
    expect(find.text('142'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('About this garden'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('About this garden'), findsOneWidget);

    // Join garden increments count live
    await tester.tap(find.text('Join Garden'));
    await pumpFrames(tester);
    expect(find.text('Joined Garden'), findsOneWidget);
    expect(find.text('143'), findsOneWidget);

    // Back returns to Explore with updated member count
    await tester.tap(find.byTooltip('Back'));
    await pumpFrames(tester);
    expect(find.text('143 members'), findsOneWidget);
  });
}
