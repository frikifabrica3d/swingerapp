// =============================================================================
// UNDO SWIPE USECASE
// =============================================================================
// Domain usecase for undoing a swipe action.
// =============================================================================

import '../entities/swipe.dart';
import '../repositories/swipes_repository.dart';

/// Usecase for undoing the last swipe.
///
/// May have restrictions:
/// - Time limit (e.g., 5 seconds)
/// - Premium feature
/// - Once per swipe
class UndoSwipe {
  const UndoSwipe(this._repository);

  final SwipesRepository _repository;

  /// Execute the undo.
  ///
  /// [fromUid] - User who performed the swipe
  /// [toUid] - Target that was swiped
  Future<SwipeResult> call({
    required String fromUid,
    required String toUid,
  }) async {
    // Validate input
    if (fromUid.isEmpty) {
      return const SwipeFailure(
        'Usuario no autenticado',
        code: 'unauthenticated',
      );
    }

    if (toUid.isEmpty) {
      return const SwipeFailure(
        'Perfil objetivo inválido',
        code: 'invalid-target',
      );
    }

    // Check if swipe exists
    final existingSwipe = await _repository.getSwipe(
      fromUid: fromUid,
      toUid: toUid,
    );

    if (existingSwipe == null) {
      return const SwipeFailure(
        'No hay swipe para deshacer',
        code: 'swipe-not-found',
      );
    }

    // Execute undo
    return _repository.undoSwipe(fromUid: fromUid, toUid: toUid);
  }
}
