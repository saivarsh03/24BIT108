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

  tearDown(() {
    appRouter.go(AppRoutes.home);
  });

  testWidgets(
      'unified search queries gardens, learning topics, and community posts',
      (tester) async {
    appRouter.go(AppRoutes.search);
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);

    expect(find.text('Try searching for'), findsOneWidget);

    await tester.tap(find.widgetWithText(ActionChip, 'Compost'));
    await pumpFrames(tester);

    expect(find.textContaining('Gardens ('), findsOneWidget);
    expect(find.text('Walled Compost Collective'), findsOneWidget);
    expect(find.textContaining('Learning Topics ('), findsOneWidget);
    expect(find.text('Home Composting Without Odors'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('Community Posts ('),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Community Posts ('), findsOneWidget);

    // Filter strictly to Learning
    await tester.scrollUntilVisible(
      find.widgetWithText(FilterChip, 'Learning'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilterChip, 'Learning'));
    await pumpFrames(tester);
    expect(find.text('Walled Compost Collective'), findsNothing);
    expect(find.text('Home Composting Without Odors'), findsOneWidget);
  });

  testWidgets('notification center persists read/unread and mark all read',
      (tester) async {
    appRouter.go(AppRoutes.notifications);
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);

    expect(find.text('Notifications (6)'), findsOneWidget);

    // Filter to Reminders
    await tester.tap(find.widgetWithText(FilterChip, 'Reminder'));
    await pumpFrames(tester);
    expect(find.text('Water balcony herb pots'), findsOneWidget);

    // Mark first reminder as read -> count drops 6 -> 5
    await tester.tap(find.byTooltip('Mark as read').first);
    await pumpFrames(tester);
    expect(find.text('Notifications (5)'), findsOneWidget);

    // Restart app and confirm 5 unread persists
    await tester.pumpWidget(const SizedBox.shrink());
    appRouter.go(AppRoutes.notifications);
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);
    expect(find.text('Notifications (5)'), findsOneWidget);

    // Mark all read -> 0 unread
    await tester.tap(find.text('Mark all read'));
    await pumpFrames(tester);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);
  });
}
