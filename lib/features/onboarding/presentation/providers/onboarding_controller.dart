import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/onboarding_steps.dart';
import '../../domain/entities/onboarding_progress.dart';
import '../../domain/repositories/onboarding_repository.dart';
import 'onboarding_state_provider.dart';

/// UI state for onboarding operations.
sealed class OnboardingUiState {
  const OnboardingUiState();
}

class OnboardingUiInitial extends OnboardingUiState {
  const OnboardingUiInitial();
}

class OnboardingUiLoading extends OnboardingUiState {
  const OnboardingUiLoading([this.message]);
  final String? message;
}

class OnboardingUiSuccess extends OnboardingUiState {
  const OnboardingUiSuccess([this.message]);
  final String? message;
}

class OnboardingUiError extends OnboardingUiState {
  const OnboardingUiError(this.message);
  final String message;
}

/// Controller for onboarding UI actions.
class OnboardingController extends StateNotifier<OnboardingUiState> {
  OnboardingController(this._repository, this._ref)
    : super(const OnboardingUiInitial());

  final OnboardingRepository _repository;
  final Ref _ref;

  /// Get current user UID.
  String? get _currentUid {
    final progress = _ref.read(onboardingProgressProvider).valueOrNull;
    return progress?.uid;
  }

  /// Complete the current step and move to next.
  Future<bool> completeStep({
    required OnboardingStep currentStep,
    OnboardingStepData? data,
  }) async {
    final uid = _currentUid;
    if (uid == null) {
      state = const OnboardingUiError('Not signed in');
      return false;
    }

    state = const OnboardingUiLoading('Saving...');

    final nextStep = currentStep.next;
    if (nextStep == null) {
      // This is the last step, complete onboarding
      return await finishOnboarding();
    }

    final result = await _repository.updateStep(
      uid: uid,
      nextStep: nextStep,
      data: data,
    );

    switch (result) {
      case OnboardingSuccess():
        state = const OnboardingUiSuccess();
        return true;
      case OnboardingError(:final message):
        state = OnboardingUiError(message);
        return false;
    }
  }

  /// Save photo step data.
  Future<bool> savePhoto(String? photoUrl) async {
    return await completeStep(
      currentStep: OnboardingStep.photo,
      data: OnboardingStepData(photoUrl: photoUrl),
    );
  }

  /// Save details step data.
  Future<bool> saveDetails({
    required String bio,
    required String gender,
  }) async {
    return await completeStep(
      currentStep: OnboardingStep.details,
      data: OnboardingStepData(bio: bio, gender: gender),
    );
  }

  /// Save interests step data.
  Future<bool> saveInterests(List<String> interests) async {
    return await completeStep(
      currentStep: OnboardingStep.interests,
      data: OnboardingStepData(interests: interests),
    );
  }

  /// Save location step data.
  Future<bool> saveLocation({
    String? city,
    String? country,
    double? latitude,
    double? longitude,
  }) async {
    return await completeStep(
      currentStep: OnboardingStep.location,
      data: OnboardingStepData(
        city: city,
        country: country,
        locationLatitude: latitude,
        locationLongitude: longitude,
      ),
    );
  }

  /// Skip current step (move to next without saving data).
  Future<bool> skipStep(OnboardingStep currentStep) async {
    return await completeStep(currentStep: currentStep);
  }

  /// Just move to start step (no data to save).
  Future<bool> startOnboarding() async {
    return await completeStep(currentStep: OnboardingStep.start);
  }

  /// Finish onboarding (mark as complete).
  Future<bool> finishOnboarding() async {
    final uid = _currentUid;
    if (uid == null) {
      state = const OnboardingUiError('Not signed in');
      return false;
    }

    state = const OnboardingUiLoading('Completing...');

    final result = await _repository.completeOnboarding(uid);

    switch (result) {
      case OnboardingSuccess():
        state = const OnboardingUiSuccess('Welcome!');
        return true;
      case OnboardingError(:final message):
        state = OnboardingUiError(message);
        return false;
    }
  }

  /// Reset UI state.
  void reset() {
    state = const OnboardingUiInitial();
  }
}

/// Provider for the onboarding controller.
final onboardingControllerProvider =
    StateNotifierProvider<OnboardingController, OnboardingUiState>((ref) {
      final repository = ref.watch(onboardingRepositoryProvider);
      return OnboardingController(repository, ref);
    });
