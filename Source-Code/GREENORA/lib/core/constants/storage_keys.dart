/// Keys used for local persistence via SharedPreferences.
abstract final class StorageKeys {
  static const String schemaVersion = 'greenora.schema_version';
  static const String onboardingCompleted = 'greenora.onboarding_completed';
  static const String userProfile = 'greenora.user_profile';
  static const String favoriteIds = 'greenora.favorite_ids';
  static const String cartItems = 'greenora.cart_items';
  static const String careTasks = 'greenora.care_tasks';
  static const String orderHistory = 'greenora.order_history';
  static const String selectedNurseryId = 'greenora.selected_nursery_id';
  static const String preferences = 'greenora.preferences';
  static const String communityLikes = 'greenora.community_liked_post_ids';
  static const String communityComments = 'greenora.community_added_comments';
  static const String learningCompletedTopics =
      'greenora.learning_completed_topics';
  static const String learningCompletedSteps =
      'greenora.learning_completed_steps';
  static const String learningBookmarkedTopics =
      'greenora.learning_bookmarked_topics';
  static const String registeredEventIds = 'greenora.registered_event_ids';
  static const String completedTaskIds = 'greenora.completed_gardening_tasks';
  static const String gardeningTasksList = 'greenora.gardening_tasks_v1';
  static const String userProfileData = 'greenora.user_profile_v1';
  static const String readNotificationIds = 'greenora.read_notification_ids';
}
