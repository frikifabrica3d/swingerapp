// =============================================================================
// DISCOVERY REPOSITORY IMPLEMENTATION
// =============================================================================
// Data layer implementation of DiscoveryRepository.
// Orchestrates datasources and applies caching.
// =============================================================================

import '../../domain/entities/discovery_filters.dart';
import '../../domain/entities/discovery_profile.dart';
import '../../domain/repositories/discovery_repository.dart';
import '../datasources/discovery_firestore_datasource.dart';
import '../mappers/discovery_mapper.dart';
import '../models/discovery_profile_model.dart';

/// Implementation of DiscoveryRepository.
/// Handles caching and coordinates with datasources.
class DiscoveryRepositoryImpl implements DiscoveryRepository {
  DiscoveryRepositoryImpl({
    required DiscoveryFirestoreDatasource firestoreDatasource,
    required SwipedIdsProvider swipedIdsProvider,
    required BlockedIdsProvider blockedIdsProvider,
  }) : _firestoreDatasource = firestoreDatasource,
       _swipedIdsProvider = swipedIdsProvider,
       _blockedIdsProvider = blockedIdsProvider;

  final DiscoveryFirestoreDatasource _firestoreDatasource;
  final SwipedIdsProvider _swipedIdsProvider;
  final BlockedIdsProvider _blockedIdsProvider;

  // Local cache of candidates
  final Map<String, List<DiscoveryProfile>> _candidatesCache = {};
  final Map<String, String?> _cursorsCache = {};

  // ===========================================================================
  // CANDIDATES
  // ===========================================================================

  @override
  Future<DiscoveryResult<DiscoveryCandidatesResult>> getCandidates({
    required String currentUserId,
    DiscoveryFilters? filters,
    int limit = 20,
    String? cursor,
  }) async {
    try {
      // Get excluded IDs
      final swipedIds = await _swipedIdsProvider.getSwipedIds(currentUserId);
      final blockedIds = await _blockedIdsProvider.getBlockedIds(currentUserId);

      // Convert filters to model
      final filtersModel = filters != null
          ? DiscoveryMapper.filtersToModel(filters)
          : null;

      // Fetch from datasource
      final result = await _firestoreDatasource.getCandidates(
        currentUserId: currentUserId,
        swipedIds: swipedIds,
        blockedIds: blockedIds,
        filters: filtersModel,
        limit: limit,
        cursor: cursor ?? _cursorsCache[currentUserId],
      );

      switch (result) {
        case DatasourceSuccess<List<DiscoveryProfileModel>>(
          :final data,
          :final hasMore,
          :final lastCursor,
        ):
          final candidatesResult = DiscoveryMapper.toResult(
            data,
            hasMore: hasMore,
            lastCursor: lastCursor,
          );

          // Update cache
          _candidatesCache[currentUserId] = candidatesResult.candidates;
          _cursorsCache[currentUserId] = candidatesResult.lastCursor;

          return DiscoverySuccess(candidatesResult);

        case DatasourceError(:final message, :final code):
          return DiscoveryError(message, code: code);
      }
    } catch (e) {
      return DiscoveryError('Error al obtener candidatos: $e');
    }
  }

  @override
  Future<DiscoveryResult<DiscoveryCandidatesResult>> prefetchCandidates({
    required String currentUserId,
    DiscoveryFilters? filters,
    int limit = 10,
    String? cursor,
  }) async {
    // Same as getCandidates but with smaller batch
    return getCandidates(
      currentUserId: currentUserId,
      filters: filters,
      limit: limit,
      cursor: cursor ?? _cursorsCache[currentUserId],
    );
  }

  @override
  Future<DiscoveryResult<DiscoveryProfile>> getCandidateById({
    required String currentUserId,
    required String candidateId,
  }) async {
    try {
      final result = await _firestoreDatasource.getCandidateById(
        candidateId: candidateId,
      );

      switch (result) {
        case DatasourceSuccess<DiscoveryProfileModel>(:final data):
          final profile = DiscoveryMapper.profileToEntity(data);
          return DiscoverySuccess(profile);

        case DatasourceError(:final message, :final code):
          return DiscoveryError(message, code: code);
      }
    } catch (e) {
      return DiscoveryError('Error al obtener perfil: $e');
    }
  }

  // ===========================================================================
  // FILTERS
  // ===========================================================================

  @override
  Future<DiscoveryResult<DiscoveryFilters>> getSavedFilters({
    required String userId,
  }) async {
    try {
      final model = await _firestoreDatasource.getFilters(userId: userId);
      final entity = DiscoveryMapper.filtersToEntity(model);
      return DiscoverySuccess(entity);
    } catch (e) {
      return DiscoveryError('Error al obtener filtros: $e');
    }
  }

  @override
  Future<DiscoveryResult<void>> saveFilters({
    required String userId,
    required DiscoveryFilters filters,
  }) async {
    try {
      final model = DiscoveryMapper.filtersToModel(filters);
      await _firestoreDatasource.saveFilters(userId: userId, filters: model);
      return const DiscoverySuccess(null);
    } catch (e) {
      return DiscoveryError('Error al guardar filtros: $e');
    }
  }

  // ===========================================================================
  // CACHE
  // ===========================================================================

  @override
  Future<void> clearCache({required String userId}) async {
    _candidatesCache.remove(userId);
    _cursorsCache.remove(userId);
  }

  @override
  int getCachedCandidateCount({required String userId}) {
    return _candidatesCache[userId]?.length ?? 0;
  }
}

// ===========================================================================
// PROVIDER INTERFACES (for dependency injection)
// ===========================================================================

/// Interface for getting swiped user IDs.
/// Implemented by SwipesRepository or a dedicated provider.
abstract class SwipedIdsProvider {
  Future<Set<String>> getSwipedIds(String userId);
}

/// Interface for getting blocked user IDs.
/// Implemented by ModerationRepository or a dedicated provider.
abstract class BlockedIdsProvider {
  Future<Set<String>> getBlockedIds(String userId);
}

/// Default implementation that returns empty sets.
class EmptySwipedIdsProvider implements SwipedIdsProvider {
  @override
  Future<Set<String>> getSwipedIds(String userId) async => {};
}

class EmptyBlockedIdsProvider implements BlockedIdsProvider {
  @override
  Future<Set<String>> getBlockedIds(String userId) async => {};
}
