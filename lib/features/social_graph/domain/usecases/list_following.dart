import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/follow_edge.dart';
import '../repositories/social_graph_repository.dart';

/// Use case for listing users that a user is following.
/// Supports cursor-based pagination.
class ListFollowing {
  final SocialGraphRepository _repository;

  ListFollowing(this._repository);

  Future<Either<Failure, List<FollowEdge>>> call(
    String uid, {
    String? lastUid,
    int limit = 20,
  }) {
    return _repository.listFollowing(uid, lastUid: lastUid, limit: limit);
  }
}
