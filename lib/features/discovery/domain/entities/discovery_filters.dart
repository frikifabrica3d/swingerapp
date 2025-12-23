// =============================================================================
// DISCOVERY FILTERS ENTITY
// =============================================================================
// Pure Dart domain entity for discovery filters.
// Defines the filtering criteria for candidate discovery.
// =============================================================================

/// Represents filtering criteria for discovery.
/// Used to narrow down potential matches based on user preferences.
class DiscoveryFilters {
  const DiscoveryFilters({
    this.minAge = 18,
    this.maxAge = 100,
    this.maxDistanceKm = 100,
    this.genders = const [],
    this.interests = const [],
    this.showOnlineOnly = false,
    this.showWithPhotoOnly = true,
  });

  /// Minimum age filter (inclusive)
  final int minAge;

  /// Maximum age filter (inclusive)
  final int maxAge;

  /// Maximum distance in kilometers
  final int maxDistanceKm;

  /// Gender preferences filter (empty = all)
  final List<String> genders;

  /// Required interests filter (empty = any)
  final List<String> interests;

  /// Only show users who are currently online
  final bool showOnlineOnly;

  /// Only show users who have at least one photo
  final bool showWithPhotoOnly;

  // ===========================================================================
  // DERIVED PROPERTIES
  // ===========================================================================

  /// Whether any gender filter is applied
  bool get hasGenderFilter => genders.isNotEmpty;

  /// Whether any interest filter is applied
  bool get hasInterestFilter => interests.isNotEmpty;

  /// Whether any filter is active (not default)
  bool get hasActiveFilters =>
      minAge != 18 ||
      maxAge != 100 ||
      maxDistanceKm != 100 ||
      hasGenderFilter ||
      hasInterestFilter ||
      showOnlineOnly ||
      !showWithPhotoOnly;

  /// Age range as a string
  String get ageRangeText => '$minAge - $maxAge años';

  /// Distance as a string
  String get distanceText => '$maxDistanceKm km';

  // ===========================================================================
  // FACTORY CONSTRUCTORS
  // ===========================================================================

  /// Default/no filters
  factory DiscoveryFilters.none() => const DiscoveryFilters();

  /// Filters from a map (for storage/restoration)
  factory DiscoveryFilters.fromMap(Map<String, dynamic> map) {
    return DiscoveryFilters(
      minAge: map['minAge'] as int? ?? 18,
      maxAge: map['maxAge'] as int? ?? 100,
      maxDistanceKm: map['maxDistanceKm'] as int? ?? 100,
      genders: List<String>.from(map['genders'] ?? []),
      interests: List<String>.from(map['interests'] ?? []),
      showOnlineOnly: map['showOnlineOnly'] as bool? ?? false,
      showWithPhotoOnly: map['showWithPhotoOnly'] as bool? ?? true,
    );
  }

  // ===========================================================================
  // SERIALIZATION
  // ===========================================================================

  /// Convert to map for storage
  Map<String, dynamic> toMap() {
    return {
      'minAge': minAge,
      'maxAge': maxAge,
      'maxDistanceKm': maxDistanceKm,
      'genders': genders,
      'interests': interests,
      'showOnlineOnly': showOnlineOnly,
      'showWithPhotoOnly': showWithPhotoOnly,
    };
  }

  // ===========================================================================
  // COPY WITH
  // ===========================================================================

  DiscoveryFilters copyWith({
    int? minAge,
    int? maxAge,
    int? maxDistanceKm,
    List<String>? genders,
    List<String>? interests,
    bool? showOnlineOnly,
    bool? showWithPhotoOnly,
  }) {
    return DiscoveryFilters(
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      genders: genders ?? this.genders,
      interests: interests ?? this.interests,
      showOnlineOnly: showOnlineOnly ?? this.showOnlineOnly,
      showWithPhotoOnly: showWithPhotoOnly ?? this.showWithPhotoOnly,
    );
  }

  // ===========================================================================
  // EQUALITY
  // ===========================================================================

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiscoveryFilters &&
          runtimeType == other.runtimeType &&
          minAge == other.minAge &&
          maxAge == other.maxAge &&
          maxDistanceKm == other.maxDistanceKm &&
          _listEquals(genders, other.genders) &&
          _listEquals(interests, other.interests) &&
          showOnlineOnly == other.showOnlineOnly &&
          showWithPhotoOnly == other.showWithPhotoOnly;

  @override
  int get hashCode => Object.hash(
    minAge,
    maxAge,
    maxDistanceKm,
    Object.hashAll(genders),
    Object.hashAll(interests),
    showOnlineOnly,
    showWithPhotoOnly,
  );

  bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  String toString() =>
      'DiscoveryFilters(age: $minAge-$maxAge, distance: ${maxDistanceKm}km)';
}
