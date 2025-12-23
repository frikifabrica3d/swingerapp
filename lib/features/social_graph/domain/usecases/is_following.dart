import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../repositories/social_graph_repository.dart';

/// Use case for checking if a user is following another user.
/// Returns true if the follow edge exists, false otherwise.
class IsFollowing {
  final SocialGraphRepository _repository;

  IsFollowing(this._repository);

  Future<Either<Failure, bool>> call(String fromUid, String toUid) {
    return _repository.isFollowing(fromUid, toUid);
  }
}
