import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/models/learning_topic.dart';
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

  Future<void> openLearn(WidgetTester tester) async {
    appRouter.go(AppRoutes.learn);
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);
  }

  tearDown(() {
    appRouter.go(AppRoutes.home);
  });

  testWidgets('displays all 6 required learning categories and filters guides',
      (tester) async {
    await openLearn(tester);

    for (final category in LearningCategory.values) {
      expect(find.text(category.label), findsWidgets);
    }

    // Filter to Composting
    final compostChip = find.widgetWithText(FilterChip, 'Composting');
    await tester.ensureVisible(compostChip);
    await tester.tap(compostChip);
    await pumpFrames(tester);

    expect(find.text('Home Composting Without Odors'), findsOneWidget);
    expect(find.text('1 guide'), findsOneWidget);
  });

  testWidgets('tracks step percentages and persists completed topics locally',
      (tester) async {
    await openLearn(tester);

    final compostChip = find.widgetWithText(FilterChip, 'Composting');
    await tester.ensureVisible(compostChip);
    await tester.tap(compostChip);
    await pumpFrames(tester);

    final guideTitle = find.text('Home Composting Without Odors');
    await tester.ensureVisible(guideTitle);
    await tester.tap(guideTitle);
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));

    expect(find.text('Lesson Progress'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);

    // Check first step -> updates live to 25%
    await tester.scrollUntilVisible(
      find.text('Chop large scraps into bite-sized pieces'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -140));
    await pumpFrames(tester);
    await tester.tap(find.text('Chop large scraps into bite-sized pieces'));
    await pumpFrames(tester);

    await tester.scrollUntilVisible(
      find.text('25%'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('25%'), findsOneWidget);

    // Complete entire topic -> 100%
    await tester.tap(find.text('Mark as Complete'));
    await pumpFrames(tester);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    // Simulate full app restart with brand-new ProviderScope
    await tester.pumpWidget(const SizedBox.shrink());
    await openLearn(tester);

    expect(find.textContaining('1 of 8 guides completed · 13%'), findsOneWidget);
  });
}
