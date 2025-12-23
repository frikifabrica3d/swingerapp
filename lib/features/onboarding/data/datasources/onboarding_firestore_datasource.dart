import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/constants/onboarding_steps.dart';
import '../../domain/entities/onboarding_progress.dart';

/// Firestore data source for onboarding operations.
class OnboardingFirestoreDatasource {
  OnboardingFirestoreDatasource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Reference to users collection.
  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection(FirestorePaths.users);

  /// Get user document reference.
  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _usersCollection.doc(uid);

  /// Get onboarding progress for a user.
  Future<OnboardingProgress?> getProgress(String uid) async {
    final doc = await _userDoc(uid).get();
    if (!doc.exists) return null;

    return _mapDocToProgress(uid, doc.data()!);
  }

  /// Stream of onboarding progress changes.
  Stream<OnboardingProgress?> watchProgress(String uid) {
    return _userDoc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return _mapDocToProgress(uid, doc.data()!);
    });
  }

  /// Update onboarding step and associated data.
  Future<void> updateStep({
    required String uid,
    required OnboardingStep nextStep,
    Map<String, dynamic>? additionalData,
  }) async {
    final updates = <String, dynamic>{
      'onboardingStep': nextStep.value,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (additionalData != null && additionalData.isNotEmpty) {
      updates.addAll(additionalData);
    }

    await _userDoc(uid).update(updates);
  }

  /// Complete onboarding.
  Future<void> completeOnboarding(String uid) async {
    await _userDoc(uid).update({
      'onboardingStep': OnboardingStep.done.value,
      'isOnboardingComplete': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Reset onboarding to start.
  Future<void> resetOnboarding(String uid) async {
    await _userDoc(uid).update({
      'onboardingStep': OnboardingStep.start.value,
      'isOnboardingComplete': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Map Firestore document to OnboardingProgress entity.
  OnboardingProgress _mapDocToProgress(String uid, Map<String, dynamic> data) {
    return OnboardingProgress(
      uid: uid,
      currentStep: OnboardingStep.fromString(data['onboardingStep'] as String?),
      isComplete: data['isOnboardingComplete'] as bool? ?? false,
      photoUrl: data['photoUrl'] as String?,
      bio: data['bio'] as String?,
      gender: data['gender'] as String?,
      interests: _parseInterests(data['interests']),
      city: data['city'] as String?,
      country: data['country'] as String?,
      locationLatitude: (data['locationLatitude'] as num?)?.toDouble(),
      locationLongitude: (data['locationLongitude'] as num?)?.toDouble(),
    );
  }

  /// Parse interests from Firestore (handles null and type mismatches).
  List<String> _parseInterests(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.whereType<String>().toList();
    }
    return [];
  }
}
