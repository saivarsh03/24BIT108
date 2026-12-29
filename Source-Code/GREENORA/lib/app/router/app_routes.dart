/// Named route paths for GREENORA navigation.
abstract final class AppRoutes {
  // Primary bottom navigation branches
  static const String home = '/home';
  static const String explore = '/explore';
  static const String community = '/community';
  static const String learn = '/learn';
  static const String profile = '/profile';

  // Fullscreen detail, map & composer routes
  static const String gardenDetail = '/garden/:id';
  static String gardenDetailPath(String id) => '/garden/$id';
  static const String gardensMap = '/map';
  static const String createPost = '/community/create';
  static const String topicDetail = '/learn/:id';
  static String topicDetailPath(String id) => '/learn/$id';
  static const String events = '/events';
  static const String myProgress = '/progress';
  static const String tasks = '/tasks';
  static const String search = '/search';
  static const String notifications = '/notifications';

  // Reserved secondary & flow routes
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String auth = '/auth';
  static const String plantDetail = '/plant/:id';
  static const String cart = '/cart';
  static const String nurseries = '/nurseries';
}
