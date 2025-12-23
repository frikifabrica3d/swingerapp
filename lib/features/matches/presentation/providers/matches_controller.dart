import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/match.dart';
import '../../domain/repositories/matches_repository.dart';
import '../../data/datasources/matches_firestore_datasource.dart';
import '../../data/repositories/matches_repository_impl.dart';

// =============================================================================
// PROVIDERS
// =============================================================================

final matchesRepositoryProvider = Provider<MatchesRepository>((ref) {
  return MatchesRepositoryImpl(datasource: MatchesFirestoreDatasource());
});

final matchesControllerProvider =
    StateNotifierProvider<MatchesController, MatchesState>((ref) {
      final repo = ref.watch(matchesRepositoryProvider);
      return MatchesController(repo);
    });

// =============================================================================
// STATE
// =============================================================================

sealed class MatchesState {
  const MatchesState();
}

class MatchesInitial extends MatchesState {
  const MatchesInitial();
}

class MatchesLoading extends MatchesState {
  const MatchesLoading();
}

class MatchesLoaded extends MatchesState {
  const MatchesLoaded(this.matches);
  final List<Match> matches;
}

class MatchesError extends MatchesState {
  const MatchesError(this.message);
  final String message;
}

// =============================================================================
// CONTROLLER
// =============================================================================

class MatchesController extends StateNotifier<MatchesState> {
  MatchesController(this._repository) : super(const MatchesInitial());
  final MatchesRepository _repository;

  Future<void> loadMatches({required String userId}) async {
    state = const MatchesLoading();
    try {
      final matches = await _repository.getMatches(userId: userId);
      state = MatchesLoaded(matches);
    } catch (e) {
      state = MatchesError('Error al cargar matches: $e');
    }
  }

  Future<void> unmatch({
    required String matchId,
    required String userId,
  }) async {
    final currentState = state;
    if (currentState is MatchesLoaded) {
      // Optimistic update
      final updatedMatches = currentState.matches
          .where((m) => m.id != matchId)
          .toList();
      state = MatchesLoaded(updatedMatches);
    }

    try {
      await _repository.deleteMatch(matchId);
    } catch (e) {
      // Revert/Reload on error
      loadMatches(userId: userId);
    }
  }
}
