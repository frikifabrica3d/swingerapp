// =============================================================================
// DISCOVERY PROFILE MODEL
// =============================================================================
// Data layer model for Firestore serialization.
// Maps between Firestore documents and domain entities.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore model for discovery profiles.
/// Contains serialization logic for Firestore.
class DiscoveryProfileModel {
  const DiscoveryProfileModel({
    required this.uid,
    required this.displayName,
    required this.birthDate,
    required this.photoUrl,
    this.city,
    this.bio,
    this.interests = const [],
    this.additionalPhotos = const [],
    this.locationLatitude,
    this.locationLongitude,
    this.lastActive,
  });

  final String uid;
  final String displayName;
  final DateTime birthDate;
  final String photoUrl;
  final String? city;
  final String? bio;
  final List<String> interests;
  final List<String> additionalPhotos;
  final double? locationLatitude;
  final double? locationLongitude;
  final DateTime? lastActive;

  // ===========================================================================
  // DERIVED PROPERTIES
  // ===========================================================================

  /// Calculate age from birth date
  int get age {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  // ===========================================================================
  // FIRESTORE SERIALIZATION
  // ===========================================================================

  /// Create from Firestore document
  factory DiscoveryProfileModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return DiscoveryProfileModel(
      uid: doc.id,
      displayName:
          data['fullName'] as String? ??
          data['displayName'] as String? ??
          'Usuario',
      birthDate:
          (data['birthDate'] as Timestamp?)?.toDate() ?? DateTime(2000, 1, 1),
      photoUrl: data['photoUrl'] as String? ?? '',
      city: data['city'] as String?,
      bio: data['bio'] as String?,
      interests: List<String>.from(data['interests'] ?? []),
      additionalPhotos: List<String>.from(data['additionalPhotos'] ?? []),
      locationLatitude: (data['locationLatitude'] as num?)?.toDouble(),
      locationLongitude: (data['locationLongitude'] as num?)?.toDouble(),
      lastActive: (data['lastActive'] as Timestamp?)?.toDate(),
    );
  }

  /// Create from raw map (for queries with select fields)
  factory DiscoveryProfileModel.fromMap(String uid, Map<String, dynamic> data) {
    return DiscoveryProfileModel(
      uid: uid,
      displayName:
          data['fullName'] as String? ??
          data['displayName'] as String? ??
          'Usuario',
      birthDate:
          (data['birthDate'] as Timestamp?)?.toDate() ?? DateTime(2000, 1, 1),
      photoUrl: data['photoUrl'] as String? ?? '',
      city: data['city'] as String?,
      bio: data['bio'] as String?,
      interests: List<String>.from(data['interests'] ?? []),
      additionalPhotos: List<String>.from(data['additionalPhotos'] ?? []),
      locationLatitude: (data['locationLatitude'] as num?)?.toDouble(),
      locationLongitude: (data['locationLongitude'] as num?)?.toDouble(),
      lastActive: (data['lastActive'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore map (for testing/mock purposes)
  Map<String, dynamic> toFirestore() {
    return {
      'fullName': displayName,
      'birthDate': Timestamp.fromDate(birthDate),
      'photoUrl': photoUrl,
      if (city != null) 'city': city,
      if (bio != null) 'bio': bio,
      'interests': interests,
      'additionalPhotos': additionalPhotos,
      if (locationLatitude != null) 'locationLatitude': locationLatitude,
      if (locationLongitude != null) 'locationLongitude': locationLongitude,
      if (lastActive != null) 'lastActive': Timestamp.fromDate(lastActive!),
    };
  }

  // ===========================================================================
  // VALIDATION
  // ===========================================================================

  /// Check if profile has minimum required data for discovery
  bool get isValidForDiscovery =>
      displayName.isNotEmpty && photoUrl.isNotEmpty && age >= 18;

  @override
  String toString() =>
      'DiscoveryProfileModel(uid: $uid, name: $displayName, age: $age)';
}
