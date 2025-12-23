import '../../core/constants/onboarding_steps.dart';

/// Defines all route paths in the application.
/// Centralizes path definitions for easy maintenance and deep-linking support.
abstract class RoutePaths {
  RoutePaths._();

  // ============ Main Shell Routes ============

  /// Home/Feed route (default)
  static const String home = '/';

  /// Discovery route (Tinder mode)
  static const String discovery = '/discovery';

  /// Matches list route
  static const String matches = '/matches';

  /// Notifications route
  static const String notifications = '/notifications';

  /// Profile route (own profile)
  static const String profile = '/profile';

  /// User profile route (other users)
  static const String userProfile = '/user/:userId';

  /// Helper to build user profile path
  static String userProfilePath(String userId) => '/user/$userId';

  // ============ Chat Routes ============

  /// Chat list route
  static const String chatList = '/chat';

  /// Chat thread route
  static const String chatThread = '/chat/:chatId';

  /// Helper to build chat thread path
  static String chatThreadPath(String chatId) => '/chat/$chatId';

  // ============ Auth Routes ============

  /// Sign in route
  static const String signIn = '/sign-in';

  /// Sign up route (currently uses sign-in with tab)
  static const String signUp = '/sign-up';

  /// Password reset route
  static const String passwordReset = '/password-reset';

  // ============ Profile Completion ============

  /// Complete profile route (for users with incomplete profiles)
  static const String completeProfile = '/complete-profile';

  // ============ Onboarding Routes ============

  /// Base onboarding path
  static const String onboardingBase = '/onboarding';

  /// Onboarding start
  static const String onboardingStart = '/onboarding/start';

  /// Onboarding photo
  static const String onboardingPhoto = '/onboarding/photo';

  /// Onboarding details
  static const String onboardingDetails = '/onboarding/details';

  /// Onboarding interests
  static const String onboardingInterests = '/onboarding/interests';

  /// Onboarding location
  static const String onboardingLocation = '/onboarding/location';

  /// Onboarding done
  static const String onboardingDone = '/onboarding/done';

  /// Get all onboarding paths
  static List<String> get allOnboardingPaths => [
    onboardingStart,
    onboardingPhoto,
    onboardingDetails,
    onboardingInterests,
    onboardingLocation,
    onboardingDone,
  ];

  /// Check if a path is an onboarding path
  static bool isOnboardingPath(String path) {
    return path.startsWith(onboardingBase);
  }

  /// Get onboarding path for step
  static String onboardingPathForStep(OnboardingStep step) {
    return OnboardingRoutes.pathForStep(step);
  }

  // ============ Settings Routes ============

  /// Settings main route
  static const String settings = '/settings';

  /// Privacy settings
  static const String settingsPrivacy = '/settings/privacy';

  /// Notifications settings
  static const String settingsNotifications = '/settings/notifications';

  /// Account settings
  static const String settingsAccount = '/settings/account';

  /// Blocked users
  static const String settingsBlocked = '/settings/blocked';

  // ============ Content Routes ============

  /// Create post route
  static const String createPost = '/create-post';

  /// Post detail route
  static const String postDetail = '/post/:postId';

  /// Helper to build post detail path
  static String postDetailPath(String postId) => '/post/$postId';

  /// Edit profile route
  static const String editProfile = '/edit-profile';

  // ============ Stories Routes ============

  /// Stories viewer route
  static const String storyViewer = '/stories/:userId';

  /// Helper to build story viewer path
  static String storyViewerPath(String userId) => '/stories/$userId';

  // ============ Reels Routes ============

  /// Reels feed route
  static const String reels = '/reels';

  // ============ Moderation Routes ============

  /// Report route
  static const String report = '/report/:targetId';

  static String reportPath(String targetId) => '/report/$targetId';

  // ============ Auth-Protected Route Check ============

  /// Routes that don't require authentication
  static const List<String> publicRoutes = [signIn, signUp, passwordReset];

  /// Check if route is public
  static bool isPublicRoute(String path) {
    return publicRoutes.any((route) => path.startsWith(route));
  }

  /// Routes that are part of the main shell
  static const List<String> shellRoutes = [
    home,
    discovery,
    matches,
    notifications,
    profile,
  ];

  /// Check if route should show bottom nav
  static bool isShellRoute(String path) {
    return shellRoutes.any(
      (route) => path == route || (route != '/' && path.startsWith(route)),
    );
  }
}
