// =============================================================================
// GET SWIPE LIMITS USECASE
// =============================================================================
// Domain usecase for fetching user's swipe limits.
// =============================================================================

import '../entities/swipe.dart';
import '../repositories/swipes_repository.dart';

/// Usecase for getting user's swipe limits.
class GetSwipeLimits {
  const GetSwipeLimits(this._repository);

  final SwipesRepository _repository;

  /// Get current swipe limits for user.
  Future<SwipeLimits> call({required String userId}) async {
    if (userId.isEmpty) {
      return SwipeLimits.free();
    }

    return _repository.getSwipeLimits(userId: userId);
  }
}
