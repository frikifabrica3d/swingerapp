import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'route_paths.dart';
import 'guards.dart';
import '../../shared/widgets/bottom_nav_shell.dart';
import '../../core/widgets/app_scaffold.dart';

// ============ Auth Pages ============
import '../../features/auth/presentation/pages/sign_in_page.dart';

// ============ Profile Pages ============
import '../../features/profile/presentation/pages/complete_profile_page.dart';
import '../../features/profile/presentation/pages/my_profile_page.dart';
import '../../features/profile/presentation/pages/user_profile_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';

// ============ Onboarding Pages ============
import '../../features/onboarding/presentation/pages/onboarding_start_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_photo_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_details_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_interests_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_location_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_done_page.dart';

// ============ Main Shell Pages ============
import '../../features/feed/presentation/pages/home_feed_page.dart';
import '../../features/discovery/presentation/pages/discovery_deck_page.dart';
import '../../features/matches/presentation/pages/matches_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/posts/presentation/pages/create_post_page.dart';
import '../../features/posts/presentation/pages/post_detail_page.dart';

// ============ Settings Pages ============
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/chat/presentation/pages/chat_room_page.dart';
import '../../features/discovery/domain/entities/discovery_profile.dart';

// ============ Moderation Pages ============
import '../../features/moderation/presentation/pages/blocked_users_page.dart';
import '../../features/moderation/presentation/pages/report_page.dart';

/// ============================================================
/// Router Provider
/// ============================================================
///
/// Navigation Flow (Guards prevent infinite loops by checking current location):
///
/// 1. NOT AUTHENTICATED:
///    - Any route → redirect to /sign-in
///    - Exception: already on /sign-in → no redirect
///
/// 2. AUTHENTICATED, PROFILE INCOMPLETE:
///    - Any route → redirect to /complete-profile
///    - Exception: already on /complete-profile → no redirect
///
/// 3. AUTHENTICATED, PROFILE COMPLETE, ONBOARDING INCOMPLETE:
///    - Any non-onboarding route → redirect to /onboarding/<current-step>
///    - Exception: on onboarding routes → no redirect
///
/// 4. FULLY COMPLETE:
///    - Free navigation
///    - /sign-in, /complete-profile, /onboarding/* → redirect to /
///
/// LOOP PREVENTION:
/// Each guard checks if already on the target route before redirecting.
/// AuthNotifier only triggers on meaningful state changes.
///
/// ============================================================
final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: RoutePaths.home,
    debugLogDiagnostics: true,
    refreshListenable: authNotifier,
    redirect: AuthGuard.createRedirect(ref),
    routes: [
      // ============ Shell Route (Bottom Navigation) ============
      ShellRoute(
        builder: (context, state, child) =>
            BottomNavShellWrapper(location: state.uri.path, child: child),
        routes: [
          // Home/Feed
          GoRoute(
            path: RoutePaths.home,
            name: 'home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeFeedPage()),
          ),
          // Discovery
          GoRoute(
            path: RoutePaths.discovery,
            name: 'discovery',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DiscoveryDeckPage()),
          ),
          // Matches
          GoRoute(
            path: RoutePaths.matches,
            name: 'matches',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: MatchesPage()),
          ),
          // Notifications
          GoRoute(
            path: RoutePaths.notifications,
            name: 'notifications',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: NotificationsPage()),
          ),
          // Profile
          GoRoute(
            path: RoutePaths.profile,
            name: 'profile',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: MyProfilePage()),
          ),
        ],
      ),

      // ============ Auth Routes (Outside Shell) ============
      GoRoute(
        path: RoutePaths.signIn,
        name: 'signIn',
        builder: (context, state) => const SignInPage(),
      ),

      // ============ Profile Completion (Outside Shell) ============
      GoRoute(
        path: RoutePaths.completeProfile,
        name: 'completeProfile',
        builder: (context, state) => const CompleteProfilePage(),
      ),

      // ============ Onboarding Routes (Outside Shell) ============
      GoRoute(
        path: RoutePaths.onboardingStart,
        name: 'onboardingStart',
        builder: (context, state) => const OnboardingStartPage(),
      ),
      GoRoute(
        path: RoutePaths.onboardingPhoto,
        name: 'onboardingPhoto',
        builder: (context, state) => const OnboardingPhotoPage(),
      ),
      GoRoute(
        path: RoutePaths.onboardingDetails,
        name: 'onboardingDetails',
        builder: (context, state) => const OnboardingDetailsPage(),
      ),
      GoRoute(
        path: RoutePaths.onboardingInterests,
        name: 'onboardingInterests',
        builder: (context, state) => const OnboardingInterestsPage(),
      ),
      GoRoute(
        path: RoutePaths.onboardingLocation,
        name: 'onboardingLocation',
        builder: (context, state) => const OnboardingLocationPage(),
      ),
      GoRoute(
        path: RoutePaths.onboardingDone,
        name: 'onboardingDone',
        builder: (context, state) => const OnboardingDonePage(),
      ),

      // ============ Settings Routes (Outside Shell) ============
      GoRoute(
        path: RoutePaths.settings,
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
      // Settings sub-routes (placeholders)
      GoRoute(
        path: RoutePaths.settingsPrivacy,
        name: 'settingsPrivacy',
        builder: (context, state) => const PlaceholderPage(
          title: 'Privacidad',
          icon: Icons.lock_outline,
        ),
      ),
      GoRoute(
        path: RoutePaths.settingsNotifications,
        name: 'settingsNotifications',
        builder: (context, state) => const PlaceholderPage(
          title: 'Notificaciones',
          icon: Icons.notifications_outlined,
        ),
      ),
      GoRoute(
        path: RoutePaths.settingsBlocked,
        name: 'settingsBlocked',
        builder: (context, state) => const BlockedUsersPage(),
      ),

      // ============ Moderation Routes (Outside Shell) ============
      GoRoute(
        path: RoutePaths.report,
        name: 'report',
        builder: (context, state) {
          final targetId = state.pathParameters['targetId']!;
          final type = state.uri.queryParameters['type'] ?? 'user';
          return ReportPage(targetId: targetId, type: type);
        },
      ),

      // ============ Other Routes (Outside Shell) ============
      GoRoute(
        path: RoutePaths.editProfile,
        name: 'editProfile',
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        path: RoutePaths.createPost,
        name: 'createPost',
        builder: (context, state) => const CreatePostPage(),
      ),
      GoRoute(
        path: RoutePaths.postDetail,
        name: 'postDetail',
        builder: (context, state) {
          final postId = state.pathParameters['postId']!;
          return PostDetailPage(postId: postId);
        },
      ),
      GoRoute(
        path: RoutePaths.userProfile,
        name: 'userProfile',
        builder: (context, state) {
          final userId = state.pathParameters['userId']!;
          return UserProfilePage(userId: userId);
        },
      ),
      GoRoute(
        path: RoutePaths.chatThread,
        name: 'chatThread',
        builder: (context, state) {
          final chatId = state.pathParameters['chatId']!;
          final profile = state.extra as DiscoveryProfile?;
          return ChatRoomPage(matchId: chatId, partnerProfile: profile);
        },
      ),
    ],

    // ============ Error Handler ============
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Página no encontrada',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Ruta: ${state.uri.path}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => context.go(RoutePaths.home),
                icon: const Icon(Icons.home),
                label: const Text('Ir al inicio'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
});

/// Legacy class for backwards compatibility.
/// @deprecated Use routerProvider instead.
class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
}
