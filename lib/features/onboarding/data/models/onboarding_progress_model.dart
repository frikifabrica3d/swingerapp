import '../../../../core/constants/onboarding_steps.dart';
import '../../domain/entities/onboarding_progress.dart';

/// Model class for mapping between Firestore and OnboardingProgress entity.
class OnboardingProgressModel {
  const OnboardingProgressModel({
    required this.uid,
    required this.onboardingStep,
    required this.isOnboardingComplete,
    this.photoUrl,
    this.bio,
    this.gender,
    this.interests = const [],
    this.city,
    this.country,
    this.locationLatitude,
    this.locationLongitude,
  });

  final String uid;
  final String onboardingStep;
  final bool isOnboardingComplete;
  final String? photoUrl;
  final String? bio;
  final String? gender;
  final List<String> interests;
  final String? city;
  final String? country;
  final double? locationLatitude;
  final double? locationLongitude;

  /// Create from Firestore document data.
  factory OnboardingProgressModel.fromMap(
    String uid,
    Map<String, dynamic> map,
  ) {
    return OnboardingProgressModel(
      uid: uid,
      onboardingStep: map['onboardingStep'] as String? ?? 'start',
      isOnboardingComplete: map['isOnboardingComplete'] as bool? ?? false,
      photoUrl: map['photoUrl'] as String?,
      bio: map['bio'] as String?,
      gender: map['gender'] as String?,
      interests: _parseInterests(map['interests']),
      city: map['city'] as String?,
      country: map['country'] as String?,
      locationLatitude: (map['locationLatitude'] as num?)?.toDouble(),
      locationLongitude: (map['locationLongitude'] as num?)?.toDouble(),
    );
  }

  static List<String> _parseInterests(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.whereType<String>().toList();
    }
    return [];
  }

  /// Convert to domain entity.
  OnboardingProgress toEntity() {
    return OnboardingProgress(
      uid: uid,
      currentStep: OnboardingStep.fromString(onboardingStep),
      isComplete: isOnboardingComplete,
      photoUrl: photoUrl,
      bio: bio,
      gender: gender,
      interests: interests,
      city: city,
      country: country,
      locationLatitude: locationLatitude,
      locationLongitude: locationLongitude,
    );
  }

  /// Convert OnboardingStepData to Firestore update map.
  static Map<String, dynamic> stepDataToMap(OnboardingStepData data) {
    return data.toMap();
  }
}
