import 'package:go_router/go_router.dart';

import '../../features/community/screens/community_screen.dart';
import '../../features/community/screens/create_post_screen.dart';
import '../../features/events/screens/events_screen.dart';
import '../../features/explore/screens/explore_screen.dart';
import '../../features/explore/screens/garden_detail_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/learn/screens/learn_screen.dart';
import '../../features/learn/screens/topic_detail_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/nurseries/screens/gardens_map_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/progress/screens/my_progress_screen.dart';
import '../../features/search/screens/unified_search_screen.dart';
import '../../features/tasks/screens/tasks_screen.dart';
import 'app_routes.dart';
import 'app_shell.dart';
import 'page_transitions.dart';

/// Root declarative router with stateful bottom navigation shell.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              name: 'home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.explore,
              name: 'explore',
              builder: (context, state) => const ExploreScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.community,
              name: 'community',
              builder: (context, state) => const CommunityScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.learn,
              name: 'learn',
              builder: (context, state) => const LearnScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              name: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.gardenDetail,
      name: 'gardenDetail',
      pageBuilder: (context, state) {
        final gardenId = state.pathParameters['id'] ?? '';
        return greenoraPage(
          state: state,
          child: GardenDetailScreen(gardenId: gardenId),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.gardensMap,
      name: 'gardensMap',
      pageBuilder: (context, state) => greenoraPage(
        state: state,
        child: const GardensMapScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.createPost,
      name: 'createPost',
      pageBuilder: (context, state) => greenoraPage(
        state: state,
        child: const CreatePostScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.topicDetail,
      name: 'topicDetail',
      pageBuilder: (context, state) {
        final topicId = state.pathParameters['id'] ?? '';
        return greenoraPage(
          state: state,
          child: TopicDetailScreen(topicId: topicId),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.events,
      name: 'events',
      pageBuilder: (context, state) => greenoraPage(
        state: state,
        child: const EventsScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.myProgress,
      name: 'myProgress',
      pageBuilder: (context, state) => greenoraPage(
        state: state,
        child: const MyProgressScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.tasks,
      name: 'tasks',
      pageBuilder: (context, state) => greenoraPage(
        state: state,
        child: const TasksScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.search,
      name: 'search',
      pageBuilder: (context, state) => greenoraPage(
        state: state,
        child: const UnifiedSearchScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.notifications,
      name: 'notifications',
      pageBuilder: (context, state) => greenoraPage(
        state: state,
        child: const NotificationsScreen(),
      ),
    ),
  ],
);
