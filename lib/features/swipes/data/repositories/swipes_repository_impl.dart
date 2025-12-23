// =============================================================================
// SWIPES REPOSITORY IMPLEMENTATION
// =============================================================================
// Data layer implementation of SwipesRepository.
// =============================================================================

import '../../domain/entities/swipe.dart';
import '../../domain/repositories/swipes_repository.dart';
import '../datasources/swipes_firestore_datasource.dart';
import '../mappers/swipe_mapper.dart';
import '../models/swipe_model.dart';

/// Implementation of SwipesRepository.
class SwipesRepositoryImpl implements SwipesRepository {
  SwipesRepositoryImpl({required SwipesFirestoreDatasource firestoreDatasource})
    : _firestoreDatasource = firestoreDatasource;

  final SwipesFirestoreDatasource _firestoreDatasource;

  // Local cache for limits (refreshed periodically)
  final Map<String, SwipeLimits> _limitsCache = {};
  final Map<String, int> _todaySwipeCount = {};
  final Map<String, int> _todaySuperlikeCount = {};

  // ===========================================================================
  // CORE SWIPE OPERATIONS
  // ===========================================================================

  @override
  Future<SwipeResult> sendSwipe({
    required String fromUid,
    required String toUid,
    required SwipeDirection direction,
    SwipeSource source = SwipeSource.discovery,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // Create model
      final model = SwipeModel(
        fromUid: fromUid,
        toUid: toUid,
        direction: direction.value,
        createdAt: DateTime.now(),
        source: source.value,
        metadata: metadata,
      );

      // Send to datasource
      final result = await _firestoreDatasource.sendSwipe(
        fromUid: fromUid,
        toUid: toUid,
        swipe: model,
      );

      switch (result) {
        case SwipeDatasourceSuccess<SwipeModel>(
          :final data,
          :final isMatch,
          :final matchId,
        ):
          // Update local counts
          if (direction == SwipeDirection.like) {
            _todaySwipeCount[fromUid] = (_todaySwipeCount[fromUid] ?? 0) + 1;
          } else if (direction == SwipeDirection.superlike) {
            _todaySuperlikeCount[fromUid] =
                (_todaySuperlikeCount[fromUid] ?? 0) + 1;
          }

          return SwipeMapper.toSuccess(
            data,
            isMatch: isMatch,
            matchId: matchId,
          );

        case SwipeDatasourceError(:final message, :final code):
          return SwipeMapper.mapFirebaseError(code ?? 'unknown', message);
      }
    } catch (e) {
      return SwipeMapper.toFailure(e);
    }
  }

  @override
  Future<SwipeResult> undoSwipe({
    required String fromUid,
    required String toUid,
  }) async {
    try {
      // Get existing swipe first (for analytics/undo tracking)
      final existingSwipe = await getSwipe(fromUid: fromUid, toUid: toUid);

      if (existingSwipe == null) {
        return const SwipeFailure(
          'No hay swipe para deshacer',
          code: 'not-found',
        );
      }

      // Delete the swipe
      final result = await _firestoreDatasource.deleteSwipe(
        fromUid: fromUid,
        toUid: toUid,
      );

      switch (result) {
        case SwipeDatasourceSuccess():
          // Decrement local counts
          if (existingSwipe.direction == SwipeDirection.like) {
            _todaySwipeCount[fromUid] = ((_todaySwipeCount[fromUid] ?? 1) - 1)
                .clamp(0, 999);
          } else if (existingSwipe.direction == SwipeDirection.superlike) {
            _todaySuperlikeCount[fromUid] =
                ((_todaySuperlikeCount[fromUid] ?? 1) - 1).clamp(0, 999);
          }

          return SwipeSuccess(swipe: existingSwipe);

        case SwipeDatasourceError(:final message, :final code):
          return SwipeMapper.mapFirebaseError(code ?? 'unknown', message);
      }
    } catch (e) {
      return SwipeMapper.toFailure(e);
    }
  }

  @override
  Future<Swipe?> getSwipe({
    required String fromUid,
    required String toUid,
  }) async {
    final model = await _firestoreDatasource.getSwipe(
      fromUid: fromUid,
      toUid: toUid,
    );

    if (model == null) return null;
    return SwipeMapper.toEntity(model);
  }

  @override
  Future<bool> checkMutualLike({
    required String userId1,
    required String userId2,
  }) async {
    return _firestoreDatasource.checkMutualLike(
      userId1: userId1,
      userId2: userId2,
    );
  }

  // ===========================================================================
  // SWIPE HISTORY
  // ===========================================================================

  @override
  Future<List<Swipe>> getSwipeHistory({
    required String userId,
    SwipeDirection? direction,
    int limit = 50,
    String? cursor,
  }) async {
    final models = await _firestoreDatasource.getSwipeHistory(
      userId: userId,
      direction: direction?.value,
      limit: limit,
      cursor: cursor,
    );

    return SwipeMapper.toEntities(models);
  }

  @override
  Future<List<Swipe>> getLikesReceived({
    required String userId,
    int limit = 50,
  }) async {
    final models = await _firestoreDatasource.getLikesReceived(
      userId: userId,
      limit: limit,
    );

    return SwipeMapper.toEntities(models);
  }

  // ===========================================================================
  // LIMITS
  // ===========================================================================

  @override
  Future<SwipeLimits> getSwipeLimits({required String userId}) async {
    // Check cache first
    if (_limitsCache.containsKey(userId)) {
      return _limitsCache[userId]!;
    }

    // For now, use default limits
    // TODO: Fetch from user profile or subscription status
    final limits = SwipeLimits(
      dailyLikes: 100,
      usedLikes: _todaySwipeCount[userId] ?? 0,
      dailySuperlikes: 1,
      usedSuperlikes: _todaySuperlikeCount[userId] ?? 0,
      isPremium: false,
    );

    _limitsCache[userId] = limits;
    return limits;
  }

  @override
  Future<bool> canSwipe({
    required String userId,
    required SwipeDirection direction,
  }) async {
    final limits = await getSwipeLimits(userId: userId);

    switch (direction) {
      case SwipeDirection.nope:
        return true; // No limit on nopes
      case SwipeDirection.like:
        return limits.canLike;
      case SwipeDirection.superlike:
        return limits.canSuperlike;
    }
  }

  // ===========================================================================
  // CLEANUP
  // ===========================================================================

  @override
  Future<void> clearCache({required String userId}) async {
    _limitsCache.remove(userId);
    _todaySwipeCount.remove(userId);
    _todaySuperlikeCount.remove(userId);
  }
}
