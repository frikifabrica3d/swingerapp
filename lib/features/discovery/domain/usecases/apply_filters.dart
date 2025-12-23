// =============================================================================
// APPLY FILTERS USECASE
// =============================================================================
// Domain usecase for saving discovery filters.
// =============================================================================

import '../entities/discovery_filters.dart';
import '../repositories/discovery_repository.dart';

/// Usecase for saving discovery filters.
class ApplyFilters {
  const ApplyFilters(this._repository);

  final DiscoveryRepository _repository;

  /// Save filters and optionally clear cache.
  ///
  /// [userId] - User's ID
  /// [filters] - Filters to save
  /// [clearCache] - Whether to clear cached candidates
  Future<DiscoveryResult<void>> call({
    required String userId,
    required DiscoveryFilters filters,
    bool clearCache = true,
  }) async {
    if (userId.isEmpty) {
      return const DiscoveryError(
        'ID de usuario requerido',
        code: 'invalid-user-id',
      );
    }

    // Save filters
    final result = await _repository.saveFilters(
      userId: userId,
      filters: filters,
    );

    // Clear cache if successful and requested
    if (result is DiscoverySuccess && clearCache) {
      await _repository.clearCache(userId: userId);
    }

    return result;
  }
}
