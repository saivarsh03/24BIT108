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

  Future<void> openProgress(WidgetTester tester) async {
    appRouter.go(AppRoutes.myProgress);
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);
  }

  tearDown(() {
    appRouter.go(AppRoutes.home);
  });

  testWidgets('displays stats, charts, tasks, and achievements cleanly',
      (tester) async {
    await openProgress(tester);

    expect(find.text('My Progress'), findsOneWidget);
    expect(find.text('Your Growing Journey'), findsOneWidget);
    expect(find.text('Joined Gardens'), findsWidgets);
    expect(find.text('Completed Lessons'), findsWidgets);
    expect(find.text('Registered Events'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Weekly Activity'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Weekly Activity'), findsOneWidget);
    expect(find.text('Goal Breakdown'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('0 of 5 tasks completed'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('0 of 5 tasks completed'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('First Root'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('First Root'), findsOneWidget);
    expect(find.text('Daily Ritual'), findsOneWidget);
  });

  testWidgets('completing 3 tasks unlocks Daily Ritual and persists locally',
      (tester) async {
    await openProgress(tester);

    await tester.scrollUntilVisible(
      find.text('Water balcony herb pots'),
      250,
      scrollable: find.byType(Scrollable).first,
    );

    final tasks = [
      'Water balcony herb pots',
      'Turn outdoor compost bin',
      'Prune spent lavender blooms',
    ];
    for (final title in tasks) {
      await tester.ensureVisible(find.text(title));
      await pumpFrames(tester);
      await tester.tap(find.text(title));
      await pumpFrames(tester);
    }

    await tester.scrollUntilVisible(
      find.text('3 of 5 tasks completed'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('3 of 5 tasks completed'), findsOneWidget);

    // Simulate full app restart
    await tester.pumpWidget(const SizedBox.shrink());
    await openProgress(tester);

    expect(find.textContaining('1 / 6 Achievements'), findsOneWidget);
  });
}
