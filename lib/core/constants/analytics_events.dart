/// Analytics event names and parameters.
/// Centralized to avoid typos and ensure consistency.
abstract class AnalyticsEvents {
  AnalyticsEvents._();

  // ============ Authentication ============

  static const String signIn = 'sign_in';
  static const String signUp = 'sign_up';
  static const String signOut = 'sign_out';
  static const String passwordReset = 'password_reset';

  // ============ Onboarding ============

  static const String onboardingStart = 'onboarding_start';
  static const String onboardingStepComplete = 'onboarding_step_complete';
  static const String onboardingComplete = 'onboarding_complete';
  static const String onboardingSkip = 'onboarding_skip';

  // ============ Profile ============

  static const String profileView = 'profile_view';
  static const String profileEdit = 'profile_edit';
  static const String profilePhotoUpload = 'profile_photo_upload';
  static const String profilePhotoDelete = 'profile_photo_delete';

  // ============ Discovery (Tinder Mode) ============

  static const String discoverySwipeRight = 'discovery_swipe_right';
  static const String discoverySwipeLeft = 'discovery_swipe_left';
  static const String discoverySuperLike = 'discovery_super_like';
  static const String discoveryRewind = 'discovery_rewind';
  static const String discoveryMatch = 'discovery_match';

  // ============ Feed (Instagram Mode) ============

  static const String feedView = 'feed_view';
  static const String feedRefresh = 'feed_refresh';
  static const String feedLoadMore = 'feed_load_more';

  // ============ Posts ============

  static const String postCreate = 'post_create';
  static const String postView = 'post_view';
  static const String postLike = 'post_like';
  static const String postUnlike = 'post_unlike';
  static const String postComment = 'post_comment';
  static const String postShare = 'post_share';
  static const String postDelete = 'post_delete';

  // ============ Stories ============

  static const String storyCreate = 'story_create';
  static const String storyView = 'story_view';
  static const String storyReaction = 'story_reaction';

  // ============ Chat ============

  static const String chatOpen = 'chat_open';
  static const String chatMessageSend = 'chat_message_send';
  static const String chatMediaSend = 'chat_media_send';

  // ============ Social ============

  static const String userFollow = 'user_follow';
  static const String userUnfollow = 'user_unfollow';
  static const String userBlock = 'user_block';
  static const String userReport = 'user_report';

  // ============ Navigation ============

  static const String screenView = 'screen_view';
  static const String tabChange = 'tab_change';

  // ============ Errors ============

  static const String errorOccurred = 'error_occurred';
  static const String networkError = 'network_error';
}

/// Analytics parameter keys.
abstract class AnalyticsParams {
  AnalyticsParams._();

  static const String screenName = 'screen_name';
  static const String userId = 'user_id';
  static const String targetUserId = 'target_user_id';
  static const String postId = 'post_id';
  static const String chatId = 'chat_id';
  static const String storyId = 'story_id';
  static const String step = 'step';
  static const String method = 'method';
  static const String errorCode = 'error_code';
  static const String errorMessage = 'error_message';
  static const String contentType = 'content_type';
  static const String itemId = 'item_id';
  static const String success = 'success';
}
