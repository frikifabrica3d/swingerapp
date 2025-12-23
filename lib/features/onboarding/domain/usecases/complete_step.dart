import '../../../../core/constants/onboarding_steps.dart';
import '../entities/onboarding_progress.dart';
import '../repositories/onboarding_repository.dart';

/// Use case to complete a step and move to the next.
class CompleteStep {
  const CompleteStep(this._repository);

  final OnboardingRepository _repository;

  /// Complete current step and move to next.
  ///
  /// [uid] - User ID
  /// [currentStep] - The step being completed
  /// [data] - Data collected in this step
  Future<OnboardingResult<void>> call({
    required String uid,
    required OnboardingStep currentStep,
    OnboardingStepData? data,
  }) {
    final nextStep = currentStep.next;

    if (nextStep == null) {
      // Already at last step, complete onboarding
      return _repository.completeOnboarding(uid);
    }

    return _repository.updateStep(uid: uid, nextStep: nextStep, data: data);
  }
}
