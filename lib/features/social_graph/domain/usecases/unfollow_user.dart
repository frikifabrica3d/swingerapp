import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../repositories/social_graph_repository.dart';

/// Use case for unfollowing a user.
/// Removes bidirectional edges and updates counters atomically.
class UnfollowUser {
  final SocialGraphRepository _repository;

  UnfollowUser(this._repository);

  Future<Either<Failure, void>> call(String fromUid, String toUid) {
    return _repository.unfollowUser(fromUid, toUid);
  }
}
