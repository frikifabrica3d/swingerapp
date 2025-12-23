// =============================================================================
// SEND SWIPE USECASE
// =============================================================================
// Domain usecase for recording a swipe action.
// =============================================================================

import '../entities/swipe.dart';
import '../repositories/swipes_repository.dart';

/// Usecase for sending a swipe action.
///
/// Handles:
/// - Validation
/// - Limit checking
/// - Match detection
class SendSwipe {
  const SendSwipe(this._repository);

  final SwipesRepository _repository;

  /// Execute the swipe action.
  ///
  /// [fromUid] - User performing the swipe
  /// [toUid] - Target profile
  /// [direction] - Like, nope, or superlike
  /// [source] - Origin of the swipe
  Future<SwipeResult> call({
    required String fromUid,
    required String toUid,
    required SwipeDirection direction,
    SwipeSource source = SwipeSource.discovery,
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

    if (fromUid == toUid) {
      return const SwipeFailure(
        'No puedes darte like a ti mismo',
        code: 'self-swipe',
      );
    }

    // Check limits for positive swipes
    if (direction.isPositive) {
      final canSwipe = await _repository.canSwipe(
        userId: fromUid,
        direction: direction,
      );

      if (!canSwipe) {
        final limitMessage = direction == SwipeDirection.superlike
            ? 'Has agotado tus super likes de hoy'
            : 'Has agotado tus likes de hoy';

        return SwipeFailure(limitMessage, code: 'limit-exceeded');
      }
    }

    // Execute swipe
    return _repository.sendSwipe(
      fromUid: fromUid,
      toUid: toUid,
      direction: direction,
      source: source,
    );
  }
}

/// Parameters for SendSwipe usecase
class SendSwipeParams {
  const SendSwipeParams({
    required this.fromUid,
    required this.toUid,
    required this.direction,
    this.source = SwipeSource.discovery,
  });

  final String fromUid;
  final String toUid;
  final SwipeDirection direction;
  final SwipeSource source;
}
