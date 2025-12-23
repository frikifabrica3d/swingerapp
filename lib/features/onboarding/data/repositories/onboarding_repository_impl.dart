import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/onboarding_steps.dart';
import '../../domain/entities/onboarding_progress.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_firestore_datasource.dart';

/// Implementation of OnboardingRepository using Firestore.
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl({OnboardingFirestoreDatasource? datasource})
    : _datasource = datasource ?? OnboardingFirestoreDatasource();

  final OnboardingFirestoreDatasource _datasource;

  @override
  Future<OnboardingResult<OnboardingProgress>> getProgress(String uid) async {
    try {
      final progress = await _datasource.getProgress(uid);
      if (progress == null) {
        return OnboardingProgress.initial(uid)
            as OnboardingResult<OnboardingProgress>;
      }
      return OnboardingSuccess(progress);
    } on FirebaseException catch (e) {
      return OnboardingError(
        e.message ?? 'Failed to get onboarding progress',
        e.code,
      );
    } catch (e) {
      return OnboardingError('Unexpected error: $e');
    }
  }

  @override
  Stream<OnboardingProgress?> watchProgress(String uid) {
    return _datasource.watchProgress(uid);
  }

  @override
  Future<OnboardingResult<void>> updateStep({
    required String uid,
    required OnboardingStep nextStep,
    OnboardingStepData? data,
  }) async {
    try {
      await _datasource.updateStep(
        uid: uid,
        nextStep: nextStep,
        additionalData: data?.toMap(),
      );
      return const OnboardingSuccess();
    } on FirebaseException catch (e) {
      return OnboardingError(
        e.message ?? 'Failed to update onboarding step',
        e.code,
      );
    } catch (e) {
      return OnboardingError('Unexpected error: $e');
    }
  }

  @override
  Future<OnboardingResult<void>> completeOnboarding(String uid) async {
    try {
      await _datasource.completeOnboarding(uid);
      return const OnboardingSuccess();
    } on FirebaseException catch (e) {
      return OnboardingError(
        e.message ?? 'Failed to complete onboarding',
        e.code,
      );
    } catch (e) {
      return OnboardingError('Unexpected error: $e');
    }
  }

  @override
  Future<OnboardingResult<void>> resetOnboarding(String uid) async {
    try {
      await _datasource.resetOnboarding(uid);
      return const OnboardingSuccess();
    } on FirebaseException catch (e) {
      return OnboardingError(e.message ?? 'Failed to reset onboarding', e.code);
    } catch (e) {
      return OnboardingError('Unexpected error: $e');
    }
  }
}
