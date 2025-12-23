// =============================================================================
// SWIPE ENTITY
// =============================================================================
// Pure Dart domain entity for swipe actions.
// Represents a user's swipe decision on another profile.
// =============================================================================

/// Direction/type of swipe action
enum SwipeDirection {
  /// User passed/rejected the profile
  nope,

  /// User liked the profile
  like,

  /// User super-liked the profile (premium feature)
  superlike,
}

/// Extension for SwipeDirection utilities
extension SwipeDirectionX on SwipeDirection {
  /// String value for Firestore storage
  String get value {
    switch (this) {
      case SwipeDirection.nope:
        return 'nope';
      case SwipeDirection.like:
        return 'like';
      case SwipeDirection.superlike:
        return 'superlike';
    }
  }

  /// Parse from string value
  static SwipeDirection fromValue(String value) {
    switch (value.toLowerCase()) {
      case 'nope':
      case 'pass':
        return SwipeDirection.nope;
      case 'like':
        return SwipeDirection.like;
      case 'superlike':
      case 'super_like':
        return SwipeDirection.superlike;
      default:
        throw ArgumentError('Unknown swipe direction: $value');
    }
  }

  /// Whether this is a positive swipe (could lead to match)
  bool get isPositive =>
      this == SwipeDirection.like || this == SwipeDirection.superlike;

  /// Whether this is a premium action
  bool get isPremium => this == SwipeDirection.superlike;
}

/// Represents a swipe action from one user to another.
class Swipe {
  const Swipe({
    required this.fromUid,
    required this.toUid,
    required this.direction,
    required this.createdAt,
    this.source = SwipeSource.discovery,
    this.metadata,
  });

  /// User who performed the swipe
  final String fromUid;

  /// User who was swiped on
  final String toUid;

  /// Direction of the swipe
  final SwipeDirection direction;

  /// When the swipe occurred
  final DateTime createdAt;

  /// Source/origin of the swipe
  final SwipeSource source;

  /// Additional metadata (e.g., device, experiment ID)
  final Map<String, dynamic>? metadata;

  // ===========================================================================
  // DERIVED PROPERTIES
  // ===========================================================================

  /// Whether this is a like (positive swipe)
  bool get isLike => direction == SwipeDirection.like;

  /// Whether this is a nope (negative swipe)
  bool get isNope => direction == SwipeDirection.nope;

  /// Whether this is a superlike
  bool get isSuperlike => direction == SwipeDirection.superlike;

  /// Whether this could lead to a match
  bool get couldMatch => direction.isPositive;

  // ===========================================================================
  // COPY WITH
  // ===========================================================================

  Swipe copyWith({
    String? fromUid,
    String? toUid,
    SwipeDirection? direction,
    DateTime? createdAt,
    SwipeSource? source,
    Map<String, dynamic>? metadata,
  }) {
    return Swipe(
      fromUid: fromUid ?? this.fromUid,
      toUid: toUid ?? this.toUid,
      direction: direction ?? this.direction,
      createdAt: createdAt ?? this.createdAt,
      source: source ?? this.source,
      metadata: metadata ?? this.metadata,
    );
  }

  // ===========================================================================
  // EQUALITY
  // ===========================================================================

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Swipe &&
          runtimeType == other.runtimeType &&
          fromUid == other.fromUid &&
          toUid == other.toUid;

  @override
  int get hashCode => Object.hash(fromUid, toUid);

  @override
  String toString() =>
      'Swipe(from: $fromUid, to: $toUid, direction: ${direction.value})';
}

/// Source of the swipe action
enum SwipeSource {
  /// From discovery deck
  discovery,

  /// From profile view
  profile,

  /// From likes received
  likesReceived,

  /// From search
  search,
}

/// Extension for SwipeSource utilities
extension SwipeSourceX on SwipeSource {
  String get value {
    switch (this) {
      case SwipeSource.discovery:
        return 'discovery';
      case SwipeSource.profile:
        return 'profile';
      case SwipeSource.likesReceived:
        return 'likes_received';
      case SwipeSource.search:
        return 'search';
    }
  }

  static SwipeSource fromValue(String value) {
    switch (value.toLowerCase()) {
      case 'discovery':
        return SwipeSource.discovery;
      case 'profile':
        return SwipeSource.profile;
      case 'likes_received':
      case 'likesreceived':
        return SwipeSource.likesReceived;
      case 'search':
        return SwipeSource.search;
      default:
        return SwipeSource.discovery;
    }
  }
}

/// Result of a swipe action
sealed class SwipeResult {
  const SwipeResult();
}

/// Swipe was successful
class SwipeSuccess extends SwipeResult {
  const SwipeSuccess({required this.swipe, this.isMatch = false, this.matchId});

  /// The recorded swipe
  final Swipe swipe;

  /// Whether this swipe resulted in a match
  final bool isMatch;

  /// Match ID if a match was created
  final String? matchId;
}

/// Swipe failed
class SwipeFailure extends SwipeResult {
  const SwipeFailure(this.message, {this.code});

  /// Error message
  final String message;

  /// Error code
  final String? code;
}

/// User's swipe limits/quota
class SwipeLimits {
  const SwipeLimits({
    required this.dailyLikes,
    required this.usedLikes,
    required this.dailySuperlikes,
    required this.usedSuperlikes,
    this.resetsAt,
    this.isPremium = false,
  });

  /// Maximum likes per day
  final int dailyLikes;

  /// Likes used today
  final int usedLikes;

  /// Maximum superlikes per day
  final int dailySuperlikes;

  /// Superlikes used today
  final int usedSuperlikes;

  /// When limits reset
  final DateTime? resetsAt;

  /// Whether user has premium (unlimited)
  final bool isPremium;

  /// Remaining likes
  int get remainingLikes =>
      isPremium ? 999 : (dailyLikes - usedLikes).clamp(0, dailyLikes);

  /// Remaining superlikes
  int get remainingSuperlikes =>
      (dailySuperlikes - usedSuperlikes).clamp(0, dailySuperlikes);

  /// Whether user can like
  bool get canLike => isPremium || remainingLikes > 0;

  /// Whether user can superlike
  bool get canSuperlike => remainingSuperlikes > 0;

  /// Default limits for free users
  factory SwipeLimits.free() => const SwipeLimits(
    dailyLikes: 100,
    usedLikes: 0,
    dailySuperlikes: 1,
    usedSuperlikes: 0,
  );

  /// Unlimited for premium users
  factory SwipeLimits.premium() => const SwipeLimits(
    dailyLikes: 999,
    usedLikes: 0,
    dailySuperlikes: 5,
    usedSuperlikes: 0,
    isPremium: true,
  );
}
