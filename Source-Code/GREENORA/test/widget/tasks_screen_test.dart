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

  Future<void> openTasks(WidgetTester tester) async {
    appRouter.go(AppRoutes.tasks);
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);
  }

  tearDown(() {
    appRouter.go(AppRoutes.home);
  });

  testWidgets('creates, edits, completes, persists, and deletes a task',
      (tester) async {
    await openTasks(tester);

    expect(find.text('Pending (5)'), findsOneWidget);
    expect(find.text('Completed (0)'), findsOneWidget);

    // Create new task
    await tester.tap(find.text('New Task'));
    await pumpFrames(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g., Repot mint seedling'),
      'Feed basil pots',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Add helpful notes, tools, or watering cues...',
      ),
      'Dilute organic liquid kelp before morning watering.',
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Tomorrow'));
    await pumpFrames(tester);
    await tester.tap(find.text('Add Task').last);
    await pumpFrames(tester);

    expect(find.text('Pending (6)'), findsOneWidget);
    expect(find.text('Feed basil pots'), findsOneWidget);

    // Edit newly created task (it sits at top after sorting by due date? Let's locate by title)
    await tester.scrollUntilVisible(
      find.text('Feed basil pots'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -100));
    await pumpFrames(tester);
    final taskCard = find.ancestor(
      of: find.text('Feed basil pots'),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(of: taskCard, matching: find.byTooltip('Edit task')),
    );
    await pumpFrames(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g., Repot mint seedling'),
      'Feed sweet basil',
    );
    await tester.tap(find.text('Save Changes'));
    await pumpFrames(tester);
    expect(find.text('Feed sweet basil'), findsOneWidget);

    // Mark completed -> moves to Completed (1) tab
    final editedCard = find.ancestor(
      of: find.text('Feed sweet basil'),
      matching: find.byType(Card),
    );
    final checkbox = find.descendant(
      of: editedCard,
      matching: find.byType(Checkbox),
    );
    await tester.ensureVisible(checkbox);
    await pumpFrames(tester);
    await tester.tap(checkbox);
    await pumpFrames(tester);
    expect(find.text('Pending (5)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);

    // Simulate full app restart
    await tester.pumpWidget(const SizedBox.shrink());
    await openTasks(tester);
    expect(find.text('Completed (1)'), findsOneWidget);

    // Switch to Completed tab & delete with confirmation dialog
    await tester.tap(find.text('Completed (1)'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));
    expect(find.text('Feed sweet basil'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete task').first);
    await pumpFrames(tester);
    expect(find.text('Delete task?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await pumpFrames(tester);

    expect(find.text('Completed (0)'), findsOneWidget);
    expect(find.text('No completed tasks yet'), findsOneWidget);
  });
}
