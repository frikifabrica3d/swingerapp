// =============================================================================
// SWIPES REPOSITORY CONTRACT
// =============================================================================
// Domain layer contract for swipe operations.
// Implemented by data layer.
// =============================================================================

import '../entities/swipe.dart';

/// Contract for swipe operations.
/// Handles recording swipes, undo, and limits.
abstract class SwipesRepository {
  // ===========================================================================
  // CORE SWIPE OPERATIONS
  // ===========================================================================

  /// Record a swipe action.
  ///
  /// [fromUid] - User performing the swipe (must match authenticated user)
  /// [toUid] - Target profile being swiped
  /// [direction] - Like, nope, or superlike
  /// [source] - Where the swipe originated
  ///
  /// Returns [SwipeSuccess] which may include [isMatch] if mutual like.
  /// Returns [SwipeFailure] on error.
  ///
  /// **Implementation notes:**
  /// - Must validate that fromUid matches authenticated user
  /// - Must check swipe limits before allowing
  /// - Should check for mutual like to detect match
  /// - Must be idempotent (re-swiping same profile updates, doesn't duplicate)
  Future<SwipeResult> sendSwipe({
    required String fromUid,
    required String toUid,
    required SwipeDirection direction,
    SwipeSource source = SwipeSource.discovery,
    Map<String, dynamic>? metadata,
  });

  /// Undo the last swipe (if allowed).
  ///
  /// [fromUid] - User who performed the swipe
  /// [toUid] - Target profile that was swiped
  ///
  /// **Implementation notes:**
  /// - May have time limit (e.g., only within 5 seconds)
  /// - May be premium-only feature
  /// - Should restore the profile to discovery deck
  Future<SwipeResult> undoSwipe({
    required String fromUid,
    required String toUid,
  });

  /// Get a specific swipe if it exists.
  ///
  /// Useful for checking if user already swiped on a profile.
  Future<Swipe?> getSwipe({required String fromUid, required String toUid});

  /// Check if two users have matched.
  ///
  /// Returns true if both users have liked each other.
  Future<bool> checkMutualLike({
    required String userId1,
    required String userId2,
  });

  // ===========================================================================
  // SWIPE HISTORY
  // ===========================================================================

  /// Get user's swipe history.
  ///
  /// [direction] - Filter by like/nope (null = all)
  /// [limit] - Maximum results
  /// [cursor] - Pagination
  Future<List<Swipe>> getSwipeHistory({
    required String userId,
    SwipeDirection? direction,
    int limit = 50,
    String? cursor,
  });

  /// Get profiles that liked the current user.
  ///
  /// [userId] - Current user's ID
  /// [limit] - Maximum results
  ///
  /// **Note:** This may be premium-only feature.
  Future<List<Swipe>> getLikesReceived({
    required String userId,
    int limit = 50,
  });

  // ===========================================================================
  // LIMITS
  // ===========================================================================

  /// Get current swipe limits for user.
  ///
  /// Returns remaining likes/superlikes and reset time.
  Future<SwipeLimits> getSwipeLimits({required String userId});

  /// Check if user can perform a swipe action.
  ///
  /// Quick check before showing UI options.
  Future<bool> canSwipe({
    required String userId,
    required SwipeDirection direction,
  });

  // ===========================================================================
  // CLEANUP
  // ===========================================================================

  /// Clear local swipe cache.
  Future<void> clearCache({required String userId});
}
