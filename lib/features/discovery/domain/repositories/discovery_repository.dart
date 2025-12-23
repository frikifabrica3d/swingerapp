// =============================================================================
// DISCOVERY REPOSITORY CONTRACT
// =============================================================================
// Domain layer contract for discovery operations.
// Implemented by data layer.
// =============================================================================

import '../entities/discovery_filters.dart';
import '../entities/discovery_profile.dart';

/// Result types for discovery operations
sealed class DiscoveryResult<T> {
  const DiscoveryResult();
}

/// Successful discovery operation
class DiscoverySuccess<T> extends DiscoveryResult<T> {
  const DiscoverySuccess(this.data);
  final T data;
}

/// Failed discovery operation
class DiscoveryError<T> extends DiscoveryResult<T> {
  const DiscoveryError(this.message, {this.code, this.exception});

  final String message;
  final String? code;
  final Object? exception;
}

/// Contract for discovery operations.
/// Implementations handle fetching and filtering discovery candidates.
abstract class DiscoveryRepository {
  // ===========================================================================
  // CANDIDATES
  // ===========================================================================

  /// Get discovery candidates for the current user.
  ///
  /// [currentUserId] - The authenticated user's ID
  /// [filters] - Optional filtering criteria
  /// [limit] - Maximum number of candidates to return
  /// [cursor] - Pagination cursor (last document ID)
  ///
  /// Returns [DiscoveryCandidatesResult] with profiles and pagination info.
  ///
  /// **Implementation notes:**
  /// - Must exclude already-swiped profiles
  /// - Must exclude blocked users
  /// - Must apply filters if provided
  /// - Should prioritize by relevance/distance if possible
  Future<DiscoveryResult<DiscoveryCandidatesResult>> getCandidates({
    required String currentUserId,
    DiscoveryFilters? filters,
    int limit = 20,
    String? cursor,
  });

  /// Prefetch more candidates in background.
  ///
  /// Called when the deck is running low on candidates.
  /// Same signature as [getCandidates] but intended for background use.
  Future<DiscoveryResult<DiscoveryCandidatesResult>> prefetchCandidates({
    required String currentUserId,
    DiscoveryFilters? filters,
    int limit = 10,
    String? cursor,
  });

  /// Get a single candidate profile by ID.
  ///
  /// Useful for refreshing a profile or viewing from other contexts.
  Future<DiscoveryResult<DiscoveryProfile>> getCandidateById({
    required String currentUserId,
    required String candidateId,
  });

  // ===========================================================================
  // FILTERS
  // ===========================================================================

  /// Get saved filters for the user.
  Future<DiscoveryResult<DiscoveryFilters>> getSavedFilters({
    required String userId,
  });

  /// Save filters for the user.
  Future<DiscoveryResult<void>> saveFilters({
    required String userId,
    required DiscoveryFilters filters,
  });

  // ===========================================================================
  // CACHE / REFRESH
  // ===========================================================================

  /// Clear cached candidates and force fresh fetch.
  Future<void> clearCache({required String userId});

  /// Get the number of remaining candidates in the local cache.
  int getCachedCandidateCount({required String userId});
}
