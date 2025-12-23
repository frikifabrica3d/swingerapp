import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../repositories/social_graph_repository.dart';

/// Use case for following a user.
/// Creates bidirectional edges and updates counters atomically.
class FollowUser {
  final SocialGraphRepository _repository;

  FollowUser(this._repository);

  Future<Either<Failure, void>> call(String fromUid, String toUid) {
    return _repository.followUser(fromUid, toUid);
  }
}
