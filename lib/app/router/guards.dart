import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_state_provider.dart';
import '../../features/profile/presentation/providers/my_profile_provider.dart';
import '../../features/onboarding/presentation/providers/onboarding_state_provider.dart';
import 'route_paths.dart';

/// Route guards for authentication, profile, and onboarding.
class AuthGuard {
  AuthGuard._();

  /// Creates the redirect function for GoRouter.
  /// Implements the following flow:
  /// 1. Not authenticated -> /sign-in
  /// 2. Authenticated, profile incomplete -> /complete-profile
  /// 3. Authenticated, profile complete, onboarding incomplete -> /onboarding/{step}
  /// 4. All complete -> /home
  static String? Function(BuildContext, GoRouterState) createRedirect(Ref ref) {
    return (BuildContext context, GoRouterState state) {
      final authState = ref.read(authStateProvider);
      final profileState = ref.read(myProfileProvider);
      final onboardingState = ref.read(onboardingProgressProvider);

      // While auth is loading, don't redirect
      if (authState.isLoading) {
        return null;
      }

      // Check if there's an auth error (treat as not authenticated)
      if (authState.hasError) {
        if (state.matchedLocation != RoutePaths.signIn) {
          return RoutePaths.signIn;
        }
        return null;
      }

      final user = authState.valueOrNull;
      final isAuthenticated = user != null;
      final currentPath = state.matchedLocation;

      // Define page states
      final isOnSignInPage = currentPath == RoutePaths.signIn;
      final isOnCompleteProfilePage = currentPath == RoutePaths.completeProfile;
      final isOnOnboardingPage = RoutePaths.isOnboardingPath(currentPath);

      // ============ NOT AUTHENTICATED ============
      if (!isAuthenticated) {
        if (!isOnSignInPage) {
          return RoutePaths.signIn;
        }
        return null;
      }

      // ============ AUTHENTICATED ============
      final profile = profileState.valueOrNull;
      final onboardingProgress = onboardingState.valueOrNull;

      // If profile is loading, don't redirect yet
      if (profileState.isLoading) {
        return null;
      }

      // ============ PROFILE INCOMPLETE ============
      if (profile != null && profile.needsCompletion) {
        // Redirect to complete-profile unless already there
        if (!isOnCompleteProfilePage) {
          return RoutePaths.completeProfile;
        }
        return null;
      }

      // If on complete-profile but profile is complete, redirect away
      if (isOnCompleteProfilePage &&
          profile != null &&
          !profile.needsCompletion) {
        // Check onboarding status
        if (onboardingProgress != null && !onboardingProgress.isComplete) {
          return RoutePaths.onboardingPathForStep(
            onboardingProgress.currentStep,
          );
        }
        return RoutePaths.home;
      }

      // ============ ONBOARDING CHECK ============
      // Only check if profile is complete
      if (profile != null && profile.hasRequiredFields) {
        // If onboarding is loading, don't redirect yet
        if (onboardingState.isLoading) {
          return null;
        }

        // If onboarding is not complete
        if (onboardingProgress != null && !onboardingProgress.isComplete) {
          // If trying to access home or sign-in, redirect to current onboarding step
          if (currentPath == RoutePaths.home || isOnSignInPage) {
            return RoutePaths.onboardingPathForStep(
              onboardingProgress.currentStep,
            );
          }
          // Allow staying on onboarding pages
          if (isOnOnboardingPage) {
            return null;
          }
          // Redirect other pages to onboarding
          return RoutePaths.onboardingPathForStep(
            onboardingProgress.currentStep,
          );
        }

        // Onboarding is complete - redirect from onboarding pages to home
        if (isOnOnboardingPage &&
            (onboardingProgress == null || onboardingProgress.isComplete)) {
          return RoutePaths.home;
        }
      }

      // ============ ON SIGN-IN PAGE BUT FULLY COMPLETE ============
      if (isOnSignInPage) {
        if (profile != null && !profile.needsCompletion) {
          if (onboardingProgress != null && !onboardingProgress.isComplete) {
            return RoutePaths.onboardingPathForStep(
              onboardingProgress.currentStep,
            );
          }
          return RoutePaths.home;
        }
      }

      // No redirect needed
      return null;
    };
  }
}

/// Provider for router refresh notifier.
/// Notifies GoRouter when auth state, profile, or onboarding changes.
class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._ref) {
    // Listen to auth state changes
    _ref.listen(authStateProvider, (previous, next) {
      if (previous?.valueOrNull?.uid != next.valueOrNull?.uid) {
        notifyListeners();
      }
      if (previous?.isLoading == true && next.isLoading == false) {
        notifyListeners();
      }
    });

    // Listen to profile state changes
    _ref.listen(myProfileProvider, (previous, next) {
      final prevNeedsCompletion = previous?.valueOrNull?.needsCompletion;
      final nextNeedsCompletion = next.valueOrNull?.needsCompletion;

      if (prevNeedsCompletion != nextNeedsCompletion) {
        notifyListeners();
      }
      if (previous?.isLoading == true && next.isLoading == false) {
        notifyListeners();
      }
    });

    // Listen to onboarding state changes
    _ref.listen(onboardingProgressProvider, (previous, next) {
      final prevStep = previous?.valueOrNull?.currentStep;
      final nextStep = next.valueOrNull?.currentStep;
      final prevComplete = previous?.valueOrNull?.isComplete;
      final nextComplete = next.valueOrNull?.isComplete;

      if (prevStep != nextStep || prevComplete != nextComplete) {
        notifyListeners();
      }
      if (previous?.isLoading == true && next.isLoading == false) {
        notifyListeners();
      }
    });
  }

  final Ref _ref;
}

/// Provider for the auth notifier.
final authNotifierProvider = Provider<AuthNotifier>((ref) {
  return AuthNotifier(ref);
});
