import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_pump.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> openCommunity(WidgetTester tester) async {
    appRouter.go(AppRoutes.community);
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);
  }

  tearDown(() {
    appRouter.go(AppRoutes.home);
  });

  testWidgets('renders posts, announcements, authors, dates, likes, and comments',
      (tester) async {
    await openCommunity(tester);

    expect(find.text('Maya Lin'), findsOneWidget);
    expect(find.textContaining('2h ago'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('2 Comments'), findsOneWidget);

    // Filter to Announcements only
    await tester.tap(find.widgetWithText(FilterChip, 'Announcements'));
    await pumpFrames(tester);
    expect(find.text('GREENORA Studio'), findsOneWidget);
    expect(find.text('Maya Lin'), findsNothing);
  });

  testWidgets('toggles like and posts a new comment in comments sheet',
      (tester) async {
    await openCommunity(tester);

    // Like Maya Lin's post
    await tester.tap(find.text('24'));
    await pumpFrames(tester);
    expect(find.text('25'), findsOneWidget);

    // Open comments sheet
    await tester.tap(find.text('2 Comments'));
    await pumpFrames(tester);
    expect(find.text('Comments (2)'), findsOneWidget);

    // Add a new comment
    await tester.enterText(
      find.widgetWithText(TextField, 'Write a friendly comment...'),
      'Beautiful seedlings!',
    );
    await tester.tap(find.byTooltip('Send comment'));
    await pumpFrames(tester);

    expect(find.text('Comments (3)'), findsOneWidget);
    expect(find.text('Beautiful seedlings!'), findsOneWidget);

    await tester.tap(find.byTooltip('Close comments'));
    await pumpFrames(tester);
    expect(find.text('3 Comments'), findsOneWidget);
  });

  testWidgets('publishes a new gardening post to top of feed', (tester) async {
    await openCommunity(tester);

    await tester.tap(find.text('New Post'));
    await pumpFrames(tester);

    await tester.enterText(
      find.widgetWithText(
        TextField,
        'Share a harvest, tip, or garden moment...',
      ),
      'My terracotta lavender pot finally bloomed!',
    );
    await tester.tap(find.text('Publish Post'));
    await pumpFrames(tester);

    expect(
      find.text('My terracotta lavender pot finally bloomed!'),
      findsOneWidget,
    );
    expect(find.text('You'), findsOneWidget);
  });
}
