import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/core/theme/theme.dart';
import 'package:greenora/core/utils/app_snackbar.dart';
import 'package:greenora/core/widgets/feedback/empty_state_view.dart';
import 'package:greenora/features/community/screens/community_screen.dart';
import 'package:greenora/features/community/screens/create_post_screen.dart';
import 'package:greenora/features/events/screens/events_screen.dart';
import 'package:greenora/features/explore/screens/explore_screen.dart';
import 'package:greenora/features/explore/screens/garden_detail_screen.dart';
import 'package:greenora/features/home/screens/home_screen.dart';
import 'package:greenora/features/learn/screens/learn_screen.dart';
import 'package:greenora/features/learn/screens/topic_detail_screen.dart';
import 'package:greenora/features/notifications/screens/notifications_screen.dart';
import 'package:greenora/features/nurseries/screens/gardens_map_screen.dart';
import 'package:greenora/features/profile/screens/profile_screen.dart';
import 'package:greenora/features/progress/screens/my_progress_screen.dart';
import 'package:greenora/features/search/screens/unified_search_screen.dart';
import 'package:greenora/features/tasks/screens/tasks_screen.dart';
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

  Widget wrapScreen(
    Widget child, {
    required ThemeData theme,
    double textScale = 1.3,
  }) {
    return ProviderScope(
      child: MaterialApp(
        theme: theme,
        builder: (context, widget) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: widget!,
        ),
        home: child,
      ),
    );
  }

  final screens = <String, Widget Function()>{
    'HomeScreen': () => const HomeScreen(),
    'ExploreScreen': () => const ExploreScreen(),
    'GardenDetailScreen': () =>
        const GardenDetailScreen(gardenId: 'garden_clay_sage'),
    'GardensMapScreen': () => const GardensMapScreen(),
    'CommunityScreen': () => const CommunityScreen(),
    'CreatePostScreen': () => const CreatePostScreen(),
    'LearnScreen': () => const LearnScreen(),
    'TopicDetailScreen': () =>
        const TopicDetailScreen(topicId: 'topic_first_pot'),
    'EventsScreen': () => const EventsScreen(),
    'MyProgressScreen': () => const MyProgressScreen(),
    'TasksScreen': () => const TasksScreen(),
    'ProfileScreen': () => const ProfileScreen(),
    'UnifiedSearchScreen': () => const UnifiedSearchScreen(),
    'NotificationsScreen': () => const NotificationsScreen(),
  };

  for (final entry in screens.entries) {
    testWidgets(
      '${entry.key} renders without overflow at 360x640 (1.3x text scale)',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          wrapScreen(entry.value(), theme: AppTheme.light, textScale: 1.3),
        );
        await pumpFrames(tester);
      },
    );
  }

  testWidgets('Key screens render cleanly in Dark Theme', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    for (final screen in [
      const HomeScreen(),
      const ExploreScreen(),
      const LearnScreen(),
      const EventsScreen(),
      const MyProgressScreen(),
      const TasksScreen(),
      const ProfileScreen(),
      const NotificationsScreen(),
    ]) {
      await tester.pumpWidget(
        wrapScreen(screen, theme: AppTheme.dark, textScale: 1.0),
      );
      await pumpFrames(tester);
    }
  });

  testWidgets('EmptyStateView renders icon, copy, and action button',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: EmptyStateView(
            icon: Icons.eco_outlined,
            title: 'Nothing planted yet',
            message: 'Add your first garden bed to begin.',
            actionLabel: 'Add Bed',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );
    await pumpFrames(tester);

    expect(find.text('Nothing planted yet'), findsOneWidget);
    expect(find.text('Add your first garden bed to begin.'), findsOneWidget);
    await tester.tap(find.text('Add Bed'));
    expect(tapped, isTrue);
  });

  testWidgets('AppSnackBar displays floating feedback with semantic icon',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => AppSnackBar.show(
                context,
                'Saved cleanly!',
                tone: SnackTone.success,
              ),
              child: const Text('Show'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show'));
    await tester.pump();
    expect(find.text('Saved cleanly!'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
  });
}
