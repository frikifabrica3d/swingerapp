import '../../../../core/constants/onboarding_steps.dart';
import '../entities/onboarding_progress.dart';

/// Result wrapper for onboarding operations.
sealed class OnboardingResult<T> {
  const OnboardingResult();
}

class OnboardingSuccess<T> extends OnboardingResult<T> {
  const OnboardingSuccess([this.data]);
  final T? data;
}

class OnboardingError<T> extends OnboardingResult<T> {
  const OnboardingError(this.message, [this.code]);
  final String message;
  final String? code;
}

/// Repository interface for onboarding operations.
/// Pure Dart - no Flutter/Firebase dependencies.
abstract class OnboardingRepository {
  /// Get current onboarding progress for a user.
  Future<OnboardingResult<OnboardingProgress>> getProgress(String uid);

  /// Stream of onboarding progress changes.
  Stream<OnboardingProgress?> watchProgress(String uid);

  /// Update onboarding step and save associated data.
  ///
  /// [uid] - User ID
  /// [nextStep] - The step to move to
  /// [data] - Optional data collected in the current step
  Future<OnboardingResult<void>> updateStep({
    required String uid,
    required OnboardingStep nextStep,
    OnboardingStepData? data,
  });

  /// Complete onboarding (set isOnboardingComplete = true).
  Future<OnboardingResult<void>> completeOnboarding(String uid);

  /// Reset onboarding to start (for testing or re-onboarding).
  Future<OnboardingResult<void>> resetOnboarding(String uid);
}
