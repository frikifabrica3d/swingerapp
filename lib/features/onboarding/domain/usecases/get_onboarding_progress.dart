import '../entities/onboarding_progress.dart';
import '../repositories/onboarding_repository.dart';

/// Use case to get current onboarding progress.
class GetOnboardingProgress {
  const GetOnboardingProgress(this._repository);

  final OnboardingRepository _repository;

  Future<OnboardingResult<OnboardingProgress>> call(String uid) {
    return _repository.getProgress(uid);
  }

  Stream<OnboardingProgress?> watch(String uid) {
    return _repository.watchProgress(uid);
  }
}
