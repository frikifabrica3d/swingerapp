import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_profile.dart';

/// Model for UserConsents with Firestore serialization.
class UserConsentsModel extends UserConsents {
  const UserConsentsModel({
    required super.termsAccepted,
    super.termsAcceptedAt,
    required super.privacyAccepted,
    super.privacyAcceptedAt,
    required super.legalNoticeAccepted,
    super.legalNoticeAcceptedAt,
    super.marketingOptIn,
    super.marketingOptInAt,
    super.cookiesAccepted,
    super.cookiesAcceptedAt,
  });

  factory UserConsentsModel.fromMap(Map<String, dynamic> map) {
    return UserConsentsModel(
      termsAccepted: map['termsAccepted'] as bool? ?? false,
      termsAcceptedAt: (map['termsAcceptedAt'] as Timestamp?)?.toDate(),
      privacyAccepted: map['privacyAccepted'] as bool? ?? false,
      privacyAcceptedAt: (map['privacyAcceptedAt'] as Timestamp?)?.toDate(),
      legalNoticeAccepted: map['legalNoticeAccepted'] as bool? ?? false,
      legalNoticeAcceptedAt: (map['legalNoticeAcceptedAt'] as Timestamp?)
          ?.toDate(),
      marketingOptIn: map['marketingOptIn'] as bool? ?? false,
      marketingOptInAt: (map['marketingOptInAt'] as Timestamp?)?.toDate(),
      cookiesAccepted: map['cookiesAccepted'] as bool? ?? false,
      cookiesAcceptedAt: (map['cookiesAcceptedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap({bool useServerTimestamp = false}) {
    final now = useServerTimestamp
        ? FieldValue.serverTimestamp()
        : Timestamp.now();

    return {
      'termsAccepted': termsAccepted,
      'termsAcceptedAt': termsAccepted ? now : null,
      'privacyAccepted': privacyAccepted,
      'privacyAcceptedAt': privacyAccepted ? now : null,
      'legalNoticeAccepted': legalNoticeAccepted,
      'legalNoticeAcceptedAt': legalNoticeAccepted ? now : null,
      'marketingOptIn': marketingOptIn,
      'marketingOptInAt': marketingOptIn ? now : null,
      'cookiesAccepted': cookiesAccepted,
      'cookiesAcceptedAt': cookiesAccepted ? now : null,
    };
  }

  factory UserConsentsModel.fromEntity(UserConsents entity) {
    return UserConsentsModel(
      termsAccepted: entity.termsAccepted,
      termsAcceptedAt: entity.termsAcceptedAt,
      privacyAccepted: entity.privacyAccepted,
      privacyAcceptedAt: entity.privacyAcceptedAt,
      legalNoticeAccepted: entity.legalNoticeAccepted,
      legalNoticeAcceptedAt: entity.legalNoticeAcceptedAt,
      marketingOptIn: entity.marketingOptIn,
      marketingOptInAt: entity.marketingOptInAt,
      cookiesAccepted: entity.cookiesAccepted,
      cookiesAcceptedAt: entity.cookiesAcceptedAt,
    );
  }
}

/// Model for UserProfile with Firestore serialization.
class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.uid,
    required super.email,
    required super.fullName,
    required super.username,
    required super.birthDate,
    required super.createdAt,
    super.photoUrl,
    super.bio,
    super.isAdultVerified,
    super.onboardingStep,
    super.isOnboardingComplete,
    super.consents,
  });

  factory UserProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return UserProfileModel(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      fullName: data['fullName'] as String? ?? '',
      username: data['username'] as String? ?? '',
      birthDate:
          (data['birthDate'] as Timestamp?)?.toDate() ?? DateTime(2000, 1, 1),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      photoUrl: data['photoUrl'] as String?,
      bio: data['bio'] as String?,
      isAdultVerified: data['isAdultVerified'] as bool? ?? false,
      onboardingStep: data['onboardingStep'] as String? ?? 'start',
      isOnboardingComplete: data['isOnboardingComplete'] as bool? ?? false,
      consents: data['consents'] != null
          ? UserConsentsModel.fromMap(data['consents'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toMap({bool useServerTimestamp = false}) {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'username': username,
      'birthDate': Timestamp.fromDate(birthDate),
      'createdAt': useServerTimestamp
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt),
      'photoUrl': photoUrl,
      'bio': bio,
      'isAdultVerified': isAdultVerified,
      'onboardingStep': onboardingStep,
      'isOnboardingComplete': isOnboardingComplete,
      'consents': consents != null
          ? UserConsentsModel.fromEntity(
              consents!,
            ).toMap(useServerTimestamp: useServerTimestamp)
          : null,
    };
  }

  UserProfile toEntity() {
    return UserProfile(
      uid: uid,
      email: email,
      fullName: fullName,
      username: username,
      birthDate: birthDate,
      createdAt: createdAt,
      photoUrl: photoUrl,
      bio: bio,
      isAdultVerified: isAdultVerified,
      onboardingStep: onboardingStep,
      isOnboardingComplete: isOnboardingComplete,
      consents: consents,
    );
  }

  factory UserProfileModel.fromEntity(UserProfile entity) {
    return UserProfileModel(
      uid: entity.uid,
      email: entity.email,
      fullName: entity.fullName,
      username: entity.username,
      birthDate: entity.birthDate,
      createdAt: entity.createdAt,
      photoUrl: entity.photoUrl,
      bio: entity.bio,
      isAdultVerified: entity.isAdultVerified,
      onboardingStep: entity.onboardingStep,
      isOnboardingComplete: entity.isOnboardingComplete,
      consents: entity.consents,
    );
  }
}
