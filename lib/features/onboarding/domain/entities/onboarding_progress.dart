import '../../../../core/constants/onboarding_steps.dart';

/// Onboarding progress entity.
/// Pure Dart - no Flutter/Firebase dependencies.
class OnboardingProgress {
  const OnboardingProgress({
    required this.uid,
    required this.currentStep,
    required this.isComplete,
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
  final OnboardingStep currentStep;
  final bool isComplete;

  // Photo step data
  final String? photoUrl;

  // Details step data
  final String? bio;
  final String? gender;

  // Interests step data
  final List<String> interests;

  // Location step data
  final String? city;
  final String? country;
  final double? locationLatitude;
  final double? locationLongitude;

  /// Creates an initial progress for a new user
  factory OnboardingProgress.initial(String uid) {
    return OnboardingProgress(
      uid: uid,
      currentStep: OnboardingStep.start,
      isComplete: false,
    );
  }

  /// Check if photo step is complete
  bool get hasPhoto => photoUrl != null && photoUrl!.isNotEmpty;

  /// Check if details step is complete
  bool get hasDetails =>
      bio != null && bio!.length >= 10 && gender != null && gender!.isNotEmpty;

  /// Check if interests step is complete
  bool get hasInterests => interests.length >= 3;

  /// Check if location step is complete
  bool get hasLocation =>
      (city != null && city!.isNotEmpty) ||
      (locationLatitude != null && locationLongitude != null);

  /// Get completion percentage (0.0 - 1.0)
  double get completionPercentage {
    int completed = 0;
    if (currentStep.stepIndex > OnboardingStep.start.stepIndex) completed++;
    if (hasPhoto) completed++;
    if (hasDetails) completed++;
    if (hasInterests) completed++;
    if (hasLocation) completed++;
    if (isComplete) completed++;

    return completed / 6.0;
  }

  OnboardingProgress copyWith({
    String? uid,
    OnboardingStep? currentStep,
    bool? isComplete,
    String? photoUrl,
    String? bio,
    String? gender,
    List<String>? interests,
    String? city,
    String? country,
    double? locationLatitude,
    double? locationLongitude,
  }) {
    return OnboardingProgress(
      uid: uid ?? this.uid,
      currentStep: currentStep ?? this.currentStep,
      isComplete: isComplete ?? this.isComplete,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      gender: gender ?? this.gender,
      interests: interests ?? this.interests,
      city: city ?? this.city,
      country: country ?? this.country,
      locationLatitude: locationLatitude ?? this.locationLatitude,
      locationLongitude: locationLongitude ?? this.locationLongitude,
    );
  }

  @override
  String toString() =>
      'OnboardingProgress(uid: $uid, step: ${currentStep.value}, complete: $isComplete)';
}

/// Data for updating onboarding step.
class OnboardingStepData {
  const OnboardingStepData({
    this.photoUrl,
    this.bio,
    this.gender,
    this.interests,
    this.city,
    this.country,
    this.locationLatitude,
    this.locationLongitude,
  });

  final String? photoUrl;
  final String? bio;
  final String? gender;
  final List<String>? interests;
  final String? city;
  final String? country;
  final double? locationLatitude;
  final double? locationLongitude;

  /// Check if this data is empty (no fields set)
  bool get isEmpty =>
      photoUrl == null &&
      bio == null &&
      gender == null &&
      interests == null &&
      city == null &&
      country == null &&
      locationLatitude == null &&
      locationLongitude == null;

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{};
    if (photoUrl != null) map['photoUrl'] = photoUrl;
    if (bio != null) map['bio'] = bio;
    if (gender != null) map['gender'] = gender;
    if (interests != null) map['interests'] = interests;
    if (city != null) map['city'] = city;
    if (country != null) map['country'] = country;
    if (locationLatitude != null) map['locationLatitude'] = locationLatitude;
    if (locationLongitude != null) map['locationLongitude'] = locationLongitude;
    return map;
  }
}
