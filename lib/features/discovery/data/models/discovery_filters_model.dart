// =============================================================================
// DISCOVERY FILTERS MODEL
// =============================================================================
// Data layer model for filter persistence.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore model for discovery filters.
class DiscoveryFiltersModel {
  const DiscoveryFiltersModel({
    this.minAge = 18,
    this.maxAge = 100,
    this.maxDistanceKm = 100,
    this.genders = const [],
    this.interests = const [],
    this.showOnlineOnly = false,
    this.showWithPhotoOnly = true,
    this.updatedAt,
  });

  final int minAge;
  final int maxAge;
  final int maxDistanceKm;
  final List<String> genders;
  final List<String> interests;
  final bool showOnlineOnly;
  final bool showWithPhotoOnly;
  final DateTime? updatedAt;

  // ===========================================================================
  // FIRESTORE SERIALIZATION
  // ===========================================================================

  factory DiscoveryFiltersModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (data == null) return const DiscoveryFiltersModel();

    return DiscoveryFiltersModel.fromMap(data);
  }

  factory DiscoveryFiltersModel.fromMap(Map<String, dynamic> data) {
    return DiscoveryFiltersModel(
      minAge: data['minAge'] as int? ?? 18,
      maxAge: data['maxAge'] as int? ?? 100,
      maxDistanceKm: data['maxDistanceKm'] as int? ?? 100,
      genders: List<String>.from(data['genders'] ?? []),
      interests: List<String>.from(data['interests'] ?? []),
      showOnlineOnly: data['showOnlineOnly'] as bool? ?? false,
      showWithPhotoOnly: data['showWithPhotoOnly'] as bool? ?? true,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'minAge': minAge,
      'maxAge': maxAge,
      'maxDistanceKm': maxDistanceKm,
      'genders': genders,
      'interests': interests,
      'showOnlineOnly': showOnlineOnly,
      'showWithPhotoOnly': showWithPhotoOnly,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
