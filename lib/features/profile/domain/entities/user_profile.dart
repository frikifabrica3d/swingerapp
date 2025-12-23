/// User consent information.
/// Pure Dart - no Flutter dependencies.
class UserConsents {
  const UserConsents({
    required this.termsAccepted,
    this.termsAcceptedAt,
    required this.privacyAccepted,
    this.privacyAcceptedAt,
    required this.legalNoticeAccepted,
    this.legalNoticeAcceptedAt,
    this.marketingOptIn = false,
    this.marketingOptInAt,
    this.cookiesAccepted = false,
    this.cookiesAcceptedAt,
  });

  final bool termsAccepted;
  final DateTime? termsAcceptedAt;
  final bool privacyAccepted;
  final DateTime? privacyAcceptedAt;
  final bool legalNoticeAccepted;
  final DateTime? legalNoticeAcceptedAt;
  final bool marketingOptIn;
  final DateTime? marketingOptInAt;
  final bool cookiesAccepted;
  final DateTime? cookiesAcceptedAt;

  /// Creates default consents (all false).
  factory UserConsents.empty() => const UserConsents(
    termsAccepted: false,
    privacyAccepted: false,
    legalNoticeAccepted: false,
  );

  /// Checks if all required consents are accepted.
  bool get areRequiredConsentsAccepted =>
      termsAccepted && privacyAccepted && legalNoticeAccepted;

  UserConsents copyWith({
    bool? termsAccepted,
    DateTime? termsAcceptedAt,
    bool? privacyAccepted,
    DateTime? privacyAcceptedAt,
    bool? legalNoticeAccepted,
    DateTime? legalNoticeAcceptedAt,
    bool? marketingOptIn,
    DateTime? marketingOptInAt,
    bool? cookiesAccepted,
    DateTime? cookiesAcceptedAt,
  }) {
    return UserConsents(
      termsAccepted: termsAccepted ?? this.termsAccepted,
      termsAcceptedAt: termsAcceptedAt ?? this.termsAcceptedAt,
      privacyAccepted: privacyAccepted ?? this.privacyAccepted,
      privacyAcceptedAt: privacyAcceptedAt ?? this.privacyAcceptedAt,
      legalNoticeAccepted: legalNoticeAccepted ?? this.legalNoticeAccepted,
      legalNoticeAcceptedAt:
          legalNoticeAcceptedAt ?? this.legalNoticeAcceptedAt,
      marketingOptIn: marketingOptIn ?? this.marketingOptIn,
      marketingOptInAt: marketingOptInAt ?? this.marketingOptInAt,
      cookiesAccepted: cookiesAccepted ?? this.cookiesAccepted,
      cookiesAcceptedAt: cookiesAcceptedAt ?? this.cookiesAcceptedAt,
    );
  }
}

/// User profile entity.
/// Pure Dart - no Flutter dependencies.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.username,
    required this.birthDate,
    required this.createdAt,
    this.photoUrl,
    this.bio,
    this.isAdultVerified = false,
    this.onboardingStep = 'start',
    this.isOnboardingComplete = false,
    this.consents,
  });

  final String uid;
  final String email;
  final String fullName;
  final String username;
  final DateTime birthDate;
  final DateTime createdAt;
  final String? photoUrl;
  final String? bio;
  final bool isAdultVerified;
  final String onboardingStep;
  final bool isOnboardingComplete;
  final UserConsents? consents;

  /// Gets display name (full name or username).
  String get displayName => fullName.isNotEmpty ? fullName : '@$username';

  /// Gets formatted username with @.
  String get formattedUsername => '@$username';

  /// Checks if the profile has all required fields filled.
  /// These are the fields needed to use the app.
  bool get hasRequiredFields =>
      fullName.isNotEmpty &&
      fullName.length >= 3 &&
      username.isNotEmpty &&
      username.length >= 3 &&
      isAdultVerified &&
      (consents?.areRequiredConsentsAccepted ?? false);

  /// Checks if the profile needs to be completed.
  /// Returns true if any required field is missing.
  bool get needsCompletion => !hasRequiredFields;

  /// Checks if profile is fully complete (has required fields + onboarding done).
  bool get isComplete => hasRequiredFields && isOnboardingComplete;

  /// Creates an empty/minimal profile with just uid and email.
  /// Used when a user signs in but has no Firestore profile.
  factory UserProfile.minimal({required String uid, required String email}) {
    return UserProfile(
      uid: uid,
      email: email,
      fullName: '',
      username: '',
      birthDate: DateTime(1900, 1, 1), // Placeholder, will be updated
      createdAt: DateTime.now(),
      isAdultVerified: false,
      onboardingStep: 'profile_incomplete',
      isOnboardingComplete: false,
      consents: null,
    );
  }

  UserProfile copyWith({
    String? uid,
    String? email,
    String? fullName,
    String? username,
    DateTime? birthDate,
    DateTime? createdAt,
    String? photoUrl,
    String? bio,
    bool? isAdultVerified,
    String? onboardingStep,
    bool? isOnboardingComplete,
    UserConsents? consents,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      birthDate: birthDate ?? this.birthDate,
      createdAt: createdAt ?? this.createdAt,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      isAdultVerified: isAdultVerified ?? this.isAdultVerified,
      onboardingStep: onboardingStep ?? this.onboardingStep,
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
      consents: consents ?? this.consents,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          uid == other.uid;

  @override
  int get hashCode => uid.hashCode;

  @override
  String toString() => 'UserProfile(uid: $uid, username: $username)';
}
