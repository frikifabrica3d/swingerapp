// =============================================================================
// DISCOVERY PROFILE ENTITY
// =============================================================================
// Pure Dart domain entity for discovery profiles.
// Contains only the public fields needed for the discovery deck.
// NO Firebase imports. NO JSON methods.
// =============================================================================

/// Represents a user profile in the discovery deck.
/// Contains only publicly visible information for discovery.
class DiscoveryProfile {
  const DiscoveryProfile({
    required this.uid,
    required this.displayName,
    required this.age,
    required this.photoUrl,
    this.city,
    this.bio,
    this.interests = const [],
    this.additionalPhotos = const [],
    this.distanceKm,
    this.lastActive,
  });

  /// User's unique identifier
  final String uid;

  /// Display name (full name or nickname)
  final String displayName;

  /// User's age (calculated from birthDate)
  final int age;

  /// Primary profile photo URL
  final String photoUrl;

  /// User's city (optional)
  final String? city;

  /// User's bio/description (optional)
  final String? bio;

  /// List of interest IDs (e.g., ["travel", "music", "sports"])
  final List<String> interests;

  /// Additional photo URLs for the profile
  final List<String> additionalPhotos;

  /// Distance from current user in kilometers (optional, calculated)
  final double? distanceKm;

  /// Last active timestamp (for "online" indicator)
  final DateTime? lastActive;

  // ===========================================================================
  // DERIVED PROPERTIES
  // ===========================================================================

  /// All photos including primary
  List<String> get allPhotos => [photoUrl, ...additionalPhotos];

  /// Number of photos available
  int get photoCount => allPhotos.length;

  /// Whether user has a bio
  bool get hasBio => bio != null && bio!.isNotEmpty;

  /// Whether user has interests
  bool get hasInterests => interests.isNotEmpty;

  /// Whether distance is available
  bool get hasDistance => distanceKm != null;

  /// Formatted distance string (e.g., "5 km")
  String? get distanceText =>
      hasDistance ? '${distanceKm!.toStringAsFixed(0)} km' : null;

  /// Whether user was active recently (within 24 hours)
  bool get isRecentlyActive {
    if (lastActive == null) return false;
    return DateTime.now().difference(lastActive!) < const Duration(hours: 24);
  }

  // ===========================================================================
  // COPY WITH
  // ===========================================================================

  DiscoveryProfile copyWith({
    String? uid,
    String? displayName,
    int? age,
    String? photoUrl,
    String? city,
    String? bio,
    List<String>? interests,
    List<String>? additionalPhotos,
    double? distanceKm,
    DateTime? lastActive,
  }) {
    return DiscoveryProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      age: age ?? this.age,
      photoUrl: photoUrl ?? this.photoUrl,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      interests: interests ?? this.interests,
      additionalPhotos: additionalPhotos ?? this.additionalPhotos,
      distanceKm: distanceKm ?? this.distanceKm,
      lastActive: lastActive ?? this.lastActive,
    );
  }

  // ===========================================================================
  // EQUALITY
  // ===========================================================================

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiscoveryProfile &&
          runtimeType == other.runtimeType &&
          uid == other.uid;

  @override
  int get hashCode => uid.hashCode;

  @override
  String toString() => 'DiscoveryProfile(uid: $uid, displayName: $displayName)';
}

/// Result of fetching discovery candidates
class DiscoveryCandidatesResult {
  const DiscoveryCandidatesResult({
    required this.candidates,
    this.hasMore = false,
    this.lastCursor,
  });

  /// List of discovery profiles
  final List<DiscoveryProfile> candidates;

  /// Whether more candidates are available for pagination
  final bool hasMore;

  /// Cursor for pagination (last document ID or timestamp)
  final String? lastCursor;

  /// Whether the result is empty
  bool get isEmpty => candidates.isEmpty;

  /// Whether the result has candidates
  bool get isNotEmpty => candidates.isNotEmpty;

  /// Number of candidates
  int get count => candidates.length;
}
