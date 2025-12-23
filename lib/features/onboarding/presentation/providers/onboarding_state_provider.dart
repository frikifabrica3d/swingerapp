import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/onboarding_progress.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../../data/repositories/onboarding_repository_impl.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';

/// Provider for the onboarding repository.
final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return OnboardingRepositoryImpl();
});

/// Provider for watching onboarding progress.
/// Automatically updates when the authenticated user changes.
final onboardingProgressProvider = StreamProvider<OnboardingProgress?>((ref) {
  final authState = ref.watch(authStateProvider);
  final repository = ref.watch(onboardingRepositoryProvider);

  final user = authState.valueOrNull;
  if (user == null) {
    return Stream.value(null);
  }

  return repository.watchProgress(user.uid);
});

/// Provider to check if onboarding is complete.
final isOnboardingCompleteProvider = Provider<bool>((ref) {
  final progress = ref.watch(onboardingProgressProvider).valueOrNull;
  return progress?.isComplete ?? false;
});

/// Provider to get current onboarding step.
final currentOnboardingStepProvider = Provider<String?>((ref) {
  final progress = ref.watch(onboardingProgressProvider).valueOrNull;
  return progress?.currentStep.value;
});
