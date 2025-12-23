// =============================================================================
// SWIPES CONTROLLER (STANDALONE)
// =============================================================================
// Controller for swipe-specific operations not tied to discovery.
// Used for viewing swipe history, likes received, etc.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/swipe.dart';
import '../../domain/repositories/swipes_repository.dart';
import '../../data/datasources/swipes_firestore_datasource.dart';
import '../../data/repositories/swipes_repository_impl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ===========================================================================
// STATE
// ===========================================================================

/// State for swipe history view
sealed class SwipeHistoryState {
  const SwipeHistoryState();
}

class SwipeHistoryInitial extends SwipeHistoryState {
  const SwipeHistoryInitial();
}

class SwipeHistoryLoading extends SwipeHistoryState {
  const SwipeHistoryLoading();
}

class SwipeHistoryLoaded extends SwipeHistoryState {
  const SwipeHistoryLoaded({required this.swipes, this.hasMore = false});

  final List<Swipe> swipes;
  final bool hasMore;
}

class SwipeHistoryError extends SwipeHistoryState {
  const SwipeHistoryError(this.message);
  final String message;
}

// ===========================================================================
// CONTROLLER
// ===========================================================================

/// Controller for viewing swipe history and received likes.
class SwipeHistoryController extends StateNotifier<SwipeHistoryState> {
  SwipeHistoryController(this._repository) : super(const SwipeHistoryInitial());

  final SwipesRepository _repository;

  /// Load swipe history for a user.
  Future<void> loadHistory({
    required String userId,
    SwipeDirection? filterDirection,
    int limit = 50,
  }) async {
    state = const SwipeHistoryLoading();

    try {
      final swipes = await _repository.getSwipeHistory(
        userId: userId,
        direction: filterDirection,
        limit: limit,
      );

      state = SwipeHistoryLoaded(
        swipes: swipes,
        hasMore: swipes.length >= limit,
      );
    } catch (e) {
      state = SwipeHistoryError('Error al cargar historial: $e');
    }
  }

  /// Load likes received by a user.
  Future<void> loadLikesReceived({
    required String userId,
    int limit = 50,
  }) async {
    state = const SwipeHistoryLoading();

    try {
      final swipes = await _repository.getLikesReceived(
        userId: userId,
        limit: limit,
      );

      state = SwipeHistoryLoaded(
        swipes: swipes,
        hasMore: swipes.length >= limit,
      );
    } catch (e) {
      state = SwipeHistoryError('Error al cargar likes recibidos: $e');
    }
  }
}

// ===========================================================================
// PROVIDERS
// ===========================================================================

/// Swipes repository provider
final swipesRepositoryProvider = Provider<SwipesRepository>((ref) {
  final datasource = SwipesFirestoreDatasource(
    firestore: FirebaseFirestore.instance,
  );
  return SwipesRepositoryImpl(firestoreDatasource: datasource);
});

/// Swipe history controller provider
final swipeHistoryControllerProvider =
    StateNotifierProvider<SwipeHistoryController, SwipeHistoryState>((ref) {
      final repository = ref.watch(swipesRepositoryProvider);
      return SwipeHistoryController(repository);
    });

/// Swipe limits for current user
final swipeLimitsProvider = FutureProvider.family<SwipeLimits, String>((
  ref,
  userId,
) async {
  final repository = ref.watch(swipesRepositoryProvider);
  return repository.getSwipeLimits(userId: userId);
});

/// Can user perform a specific swipe type
final canSwipeProvider = FutureProvider.family<bool, CanSwipeParams>((
  ref,
  params,
) async {
  final repository = ref.watch(swipesRepositoryProvider);
  return repository.canSwipe(
    userId: params.userId,
    direction: params.direction,
  );
});

/// Parameters for canSwipeProvider
class CanSwipeParams {
  const CanSwipeParams({required this.userId, required this.direction});

  final String userId;
  final SwipeDirection direction;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CanSwipeParams &&
          runtimeType == other.runtimeType &&
          userId == other.userId &&
          direction == other.direction;

  @override
  int get hashCode => userId.hashCode ^ direction.hashCode;
}
