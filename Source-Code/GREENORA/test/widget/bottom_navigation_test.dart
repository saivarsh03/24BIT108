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

  testWidgets('switches across all 5 tabs and swaps selected icons',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: GreenoraApp()),
    );
    await pumpFrames(tester);

    final navBar = find.byType(NavigationBar);

    // Home is selected initially.
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.home_rounded)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.explore_outlined),
      ),
      findsOneWidget,
    );
    expect(find.text('Welcome to GREENORA'), findsOneWidget);

    // Explore tab
    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await pumpFrames(tester);
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.home_outlined)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.explore_rounded)),
      findsOneWidget,
    );
    expect(find.text('Explore Gardens'), findsOneWidget);

    // Community tab
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Community')),
    );
    await pumpFrames(tester);
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.groups_rounded)),
      findsOneWidget,
    );
    expect(find.text('Maya Lin'), findsOneWidget);

    // Learn tab
    await tester.tap(find.descendant(of: navBar, matching: find.text('Learn')));
    await pumpFrames(tester);
    expect(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.menu_book_rounded),
      ),
      findsOneWidget,
    );
    expect(find.text('Care Library'), findsOneWidget);

    // Profile tab
    await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await pumpFrames(tester);
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.person_rounded)),
      findsOneWidget,
    );
    expect(find.text('Joined & Saved Gardens'), findsOneWidget);
  });

  testWidgets('preserves navigation state when switching between tabs',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: GreenoraApp()),
    );
    await pumpFrames(tester);

    final navBar = find.byType(NavigationBar);

    // Filter Explore to "Flowers" (1 garden).
    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await pumpFrames(tester);
    final flowersChip = find.widgetWithText(FilterChip, 'Flowers');
    await tester.ensureVisible(flowersChip);
    await tester.tap(flowersChip);
    await pumpFrames(tester);
    expect(find.text('1 garden'), findsOneWidget);

    // Like first post on Community.
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Community')),
    );
    await pumpFrames(tester);
    final likeButton = find.text('24');
    await tester.ensureVisible(likeButton);
    await pumpFrames(tester);
    await tester.tap(likeButton);
    await pumpFrames(tester);
    expect(find.text('25'), findsOneWidget);

    // Bookmark first guide on Learn.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Learn')));
    await pumpFrames(tester);
    final learnScroll = find.descendant(
      of: find.byKey(const PageStorageKey<String>('learn_scroll')),
      matching: find.byType(Scrollable),
    ).first;
    await tester.scrollUntilVisible(
      find.text('Featured Guides'),
      250,
      scrollable: learnScroll,
    );
    final bookmarkBtn = find.byTooltip('Bookmark guide').first;
    await tester.ensureVisible(bookmarkBtn);
    await pumpFrames(tester);
    await tester.tap(bookmarkBtn);
    await pumpFrames(tester);
    await tester.scrollUntilVisible(
      find.text('1 guide(s) bookmarked for quick reading.'),
      -250,
      scrollable: learnScroll,
    );
    expect(
      find.text('1 guide(s) bookmarked for quick reading.'),
      findsOneWidget,
    );

    // Switch back to verify state is preserved.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await pumpFrames(tester);
    expect(find.text('1 garden'), findsOneWidget);

    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Community')),
    );
    await pumpFrames(tester);
    expect(find.text('25'), findsOneWidget);

    await tester.tap(find.descendant(of: navBar, matching: find.text('Learn')));
    await pumpFrames(tester);
    expect(
      find.text('1 guide(s) bookmarked for quick reading.'),
      findsOneWidget,
    );
  });
}
