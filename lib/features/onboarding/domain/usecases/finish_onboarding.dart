import '../repositories/onboarding_repository.dart';

/// Use case to finish onboarding process.
class FinishOnboarding {
  const FinishOnboarding(this._repository);

  final OnboardingRepository _repository;

  /// Mark onboarding as complete.
  Future<OnboardingResult<void>> call(String uid) {
    return _repository.completeOnboarding(uid);
  }
}
