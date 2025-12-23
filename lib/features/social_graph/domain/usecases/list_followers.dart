import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/follow_edge.dart';
import '../repositories/social_graph_repository.dart';

/// Use case for listing users that are following a user.
/// Supports cursor-based pagination.
class ListFollowers {
  final SocialGraphRepository _repository;

  ListFollowers(this._repository);

  Future<Either<Failure, List<FollowEdge>>> call(
    String uid, {
    String? lastUid,
    int limit = 20,
  }) {
    return _repository.listFollowers(uid, lastUid: lastUid, limit: limit);
  }
}
