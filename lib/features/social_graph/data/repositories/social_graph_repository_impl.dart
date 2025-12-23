import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/follow_edge.dart';
import '../../domain/repositories/social_graph_repository.dart';
import '../datasources/social_graph_firestore_datasource.dart';
import '../mappers/social_graph_mapper.dart';

/// Implementation of SocialGraphRepository.
/// Wraps the data source and handles error conversion.
class SocialGraphRepositoryImpl implements SocialGraphRepository {
  final SocialGraphDataSource _dataSource;

  SocialGraphRepositoryImpl({required SocialGraphDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Either<Failure, void>> followUser(String fromUid, String toUid) async {
    try {
      await _dataSource.followUser(fromUid, toUid);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to follow user: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> unfollowUser(
      String fromUid, String toUid) async {
    try {
      await _dataSource.unfollowUser(fromUid, toUid);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to unfollow user: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> isFollowing(
      String fromUid, String toUid) async {
    try {
      final result = await _dataSource.isFollowing(fromUid, toUid);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to check follow status: $e'));
    }
  }

  @override
  Future<Either<Failure, List<FollowEdge>>> listFollowing(
    String uid, {
    String? lastUid,
    int limit = 20,
  }) async {
    try {
      final models = await _dataSource.listFollowing(
        uid,
        lastUid: lastUid,
        limit: limit,
      );
      final entities = SocialGraphMapper.toEntityList(models);
      return Right(entities);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to list following: $e'));
    }
  }

  @override
  Future<Either<Failure, List<FollowEdge>>> listFollowers(
    String uid, {
    String? lastUid,
    int limit = 20,
  }) async {
    try {
      final models = await _dataSource.listFollowers(
        uid,
        lastUid: lastUid,
        limit: limit,
      );
      final entities = SocialGraphMapper.toEntityList(models);
      return Right(entities);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to list followers: $e'));
    }
  }
}
