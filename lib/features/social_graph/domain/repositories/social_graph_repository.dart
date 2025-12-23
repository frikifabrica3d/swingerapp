import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/follow_edge.dart';

/// Repository for social graph operations.
/// Defines the contract for follow/unfollow functionality.
abstract class SocialGraphRepository {
  /// Follow a user
  Future<Either<Failure, void>> followUser(String fromUid, String toUid);

  /// Unfollow a user
  Future<Either<Failure, void>> unfollowUser(String fromUid, String toUid);

  /// Check if fromUid is following toUid
  Future<Either<Failure, bool>> isFollowing(String fromUid, String toUid);

  /// List users that uid is following (paginated)
  Future<Either<Failure, List<FollowEdge>>> listFollowing(
    String uid, {
    String? lastUid,
    int limit = 20,
  });

  /// List users that are following uid (paginated)
  Future<Either<Failure, List<FollowEdge>>> listFollowers(
    String uid, {
    String? lastUid,
    int limit = 20,
  });
}
