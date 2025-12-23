// =============================================================================
// GET CANDIDATES USECASE
// =============================================================================
// Domain usecase for fetching discovery candidates.
// Orchestrates the discovery repository.
// =============================================================================

import '../entities/discovery_filters.dart';
import '../entities/discovery_profile.dart';
import '../repositories/discovery_repository.dart';

/// Usecase for fetching discovery candidates.
///
/// Encapsulates the business logic for:
/// - Fetching candidates with filters
/// - Handling pagination
/// - Error mapping
class GetCandidates {
  const GetCandidates(this._repository);

  final DiscoveryRepository _repository;

  /// Execute the usecase.
  ///
  /// [currentUserId] - The authenticated user's ID
  /// [filters] - Optional discovery filters
  /// [limit] - Maximum candidates to fetch
  /// [cursor] - Pagination cursor
  Future<DiscoveryResult<DiscoveryCandidatesResult>> call({
    required String currentUserId,
    DiscoveryFilters? filters,
    int limit = 20,
    String? cursor,
  }) async {
    // Validate input
    if (currentUserId.isEmpty) {
      return const DiscoveryError(
        'ID de usuario requerido',
        code: 'invalid-user-id',
      );
    }

    // Validate filters if provided
    if (filters != null) {
      if (filters.minAge < 18) {
        return const DiscoveryError(
          'Edad mínima debe ser 18 años',
          code: 'invalid-age-filter',
        );
      }
      if (filters.minAge > filters.maxAge) {
        return const DiscoveryError(
          'Rango de edad inválido',
          code: 'invalid-age-range',
        );
      }
    }

    // Delegate to repository
    return _repository.getCandidates(
      currentUserId: currentUserId,
      filters: filters,
      limit: limit,
      cursor: cursor,
    );
  }
}

/// Parameters for GetCandidates usecase (if needed for providers)
class GetCandidatesParams {
  const GetCandidatesParams({
    required this.currentUserId,
    this.filters,
    this.limit = 20,
    this.cursor,
  });

  final String currentUserId;
  final DiscoveryFilters? filters;
  final int limit;
  final String? cursor;
}
