// =============================================================================
// PREFETCH CANDIDATES USECASE
// =============================================================================
// Domain usecase for background prefetching of candidates.
// =============================================================================

import '../entities/discovery_filters.dart';
import '../entities/discovery_profile.dart';
import '../repositories/discovery_repository.dart';

/// Usecase for prefetching candidates in background.
///
/// Called when the deck is running low on candidates.
/// Similar to GetCandidates but smaller batches.
class PrefetchCandidates {
  const PrefetchCandidates(this._repository);

  final DiscoveryRepository _repository;

  /// Execute the usecase.
  ///
  /// [currentUserId] - The authenticated user's ID
  /// [filters] - Current discovery filters
  /// [cursor] - Last fetched cursor
  Future<DiscoveryResult<DiscoveryCandidatesResult>> call({
    required String currentUserId,
    DiscoveryFilters? filters,
    String? cursor,
  }) async {
    if (currentUserId.isEmpty) {
      return const DiscoveryError(
        'ID de usuario requerido',
        code: 'invalid-user-id',
      );
    }

    return _repository.prefetchCandidates(
      currentUserId: currentUserId,
      filters: filters,
      limit: 10, // Smaller batch for prefetch
      cursor: cursor,
    );
  }
}
