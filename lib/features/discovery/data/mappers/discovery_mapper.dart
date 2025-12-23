// =============================================================================
// DISCOVERY MAPPER
// =============================================================================
// Maps between data models and domain entities.
// =============================================================================

import 'dart:math';

import '../../domain/entities/discovery_filters.dart';
import '../../domain/entities/discovery_profile.dart';
import '../models/discovery_filters_model.dart';
import '../models/discovery_profile_model.dart';

/// Mapper for discovery-related conversions.
class DiscoveryMapper {
  DiscoveryMapper._();

  // ===========================================================================
  // PROFILE MAPPING
  // ===========================================================================

  /// Convert model to domain entity
  static DiscoveryProfile profileToEntity(
    DiscoveryProfileModel model, {
    double? distanceKm,
  }) {
    return DiscoveryProfile(
      uid: model.uid,
      displayName: model.displayName,
      age: model.age,
      photoUrl: model.photoUrl,
      city: model.city,
      bio: model.bio,
      interests: model.interests,
      additionalPhotos: model.additionalPhotos,
      distanceKm: distanceKm,
      lastActive: model.lastActive,
    );
  }

  /// Convert list of models to entities
  static List<DiscoveryProfile> profilesToEntities(
    List<DiscoveryProfileModel> models, {
    double? Function(DiscoveryProfileModel)? distanceCalculator,
  }) {
    return models.map((model) {
      final distance = distanceCalculator?.call(model);
      return profileToEntity(model, distanceKm: distance);
    }).toList();
  }

  /// Convert models to DiscoveryCandidatesResult
  static DiscoveryCandidatesResult toResult(
    List<DiscoveryProfileModel> models, {
    bool hasMore = false,
    String? lastCursor,
    double? Function(DiscoveryProfileModel)? distanceCalculator,
  }) {
    return DiscoveryCandidatesResult(
      candidates: profilesToEntities(
        models,
        distanceCalculator: distanceCalculator,
      ),
      hasMore: hasMore,
      lastCursor: lastCursor,
    );
  }

  // ===========================================================================
  // FILTERS MAPPING
  // ===========================================================================

  /// Convert filters model to domain entity
  static DiscoveryFilters filtersToEntity(DiscoveryFiltersModel model) {
    return DiscoveryFilters(
      minAge: model.minAge,
      maxAge: model.maxAge,
      maxDistanceKm: model.maxDistanceKm,
      genders: model.genders,
      interests: model.interests,
      showOnlineOnly: model.showOnlineOnly,
      showWithPhotoOnly: model.showWithPhotoOnly,
    );
  }

  /// Convert domain entity to model for storage
  static DiscoveryFiltersModel filtersToModel(DiscoveryFilters entity) {
    return DiscoveryFiltersModel(
      minAge: entity.minAge,
      maxAge: entity.maxAge,
      maxDistanceKm: entity.maxDistanceKm,
      genders: entity.genders,
      interests: entity.interests,
      showOnlineOnly: entity.showOnlineOnly,
      showWithPhotoOnly: entity.showWithPhotoOnly,
    );
  }

  // ===========================================================================
  // DISTANCE CALCULATION
  // ===========================================================================

  /// Calculate distance between two coordinates using Haversine formula
  /// Returns distance in kilometers
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371; // km

    final double dLat = _toRadians(lat2 - lat1);
    final double dLon = _toRadians(lon2 - lon1);

    final double a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  static double _toRadians(double degree) {
    return degree * (pi / 180);
  }
}
