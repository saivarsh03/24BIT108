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

  Future<void> openCommunity(WidgetTester tester) async {
    appRouter.go(AppRoutes.community);
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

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
    final likeButton = find.text('24');
    await tester.ensureVisible(likeButton);
    await pumpFrames(tester);
    await tester.tap(likeButton);
    await pumpFrames(tester);
    expect(find.text('25'), findsOneWidget);

    // Open comments sheet
    final commentsButton = find.text('2 Comments');
    await tester.ensureVisible(commentsButton);
    await pumpFrames(tester);
    await tester.tap(commentsButton);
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
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));

    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'e.g., Fresh basil harvest from the balcony',
      ),
      'Lavender Bloom Update',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Share what you planted, learned, or harvested today...',
      ),
      'My terracotta lavender pot finally bloomed!',
    );
    await tester.tap(find.text('Publish Post'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));

    expect(find.text('Lavender Bloom Update'), findsOneWidget);
    expect(
      find.text('My terracotta lavender pot finally bloomed!'),
      findsOneWidget,
    );
    expect(find.text('You'), findsOneWidget);
  });

  testWidgets('persists like/unlike and comments across app restarts',
      (tester) async {
    await openCommunity(tester);

    // Like post_1 (24 -> 25) and add a comment
    final likeButton = find.text('24');
    await tester.ensureVisible(likeButton);
    await pumpFrames(tester);
    await tester.tap(likeButton);
    await pumpFrames(tester);
    expect(find.text('25'), findsOneWidget);

    final commentsButton = find.text('2 Comments');
    await tester.ensureVisible(commentsButton);
    await pumpFrames(tester);
    await tester.tap(commentsButton);
    await pumpFrames(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Write a friendly comment...'),
      'Persisted across restarts!',
    );
    await tester.tap(find.byTooltip('Send comment'));
    await pumpFrames(tester);
    await tester.tap(find.byTooltip('Close comments'));
    await pumpFrames(tester);

    // Simulate a fresh app restart using a brand-new ProviderScope
    await tester.pumpWidget(const SizedBox.shrink());
    await openCommunity(tester);

    expect(find.text('25'), findsOneWidget);
    expect(find.text('3 Comments'), findsOneWidget);

    // Unlike post_1 (25 -> 24) and confirm comment + unlike persist
    final unlikeButton = find.text('25');
    await tester.ensureVisible(unlikeButton);
    await pumpFrames(tester);
    await tester.tap(unlikeButton);
    await pumpFrames(tester);
    expect(find.text('24'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await openCommunity(tester);

    expect(find.text('24'), findsOneWidget);
    expect(find.text('3 Comments'), findsOneWidget);

    final reopenedComments = find.text('3 Comments');
    await tester.ensureVisible(reopenedComments);
    await pumpFrames(tester);
    await tester.tap(reopenedComments);
    await pumpFrames(tester);
    expect(find.text('Persisted across restarts!'), findsOneWidget);
  });
}
