import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/posts_repository.dart';
import '../datasources/posts_firestore_datasource.dart';
import '../models/comment_model.dart';
import '../models/post_model.dart';

class PostsRepositoryImpl implements PostsRepository {
  final PostsFirestoreDataSource remoteDataSource;
  final FirebaseAuth firebaseAuth;
  final Uuid uuid;

  PostsRepositoryImpl({
    required this.remoteDataSource,
    FirebaseAuth? firebaseAuth,
    Uuid? uuid,
  }) : firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       uuid = uuid ?? const Uuid();

  @override
  Future<Either<Failure, void>> createPost({
    required String content,
    List<String>? mediaUrls,
  }) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure.userNotFound);
      }

      final postModel = PostModel(
        id: uuid.v4(),
        authorId: user.uid,
        content: content,
        mediaUrls: mediaUrls ?? [],
        createdAt: DateTime.now(),
      );

      await remoteDataSource.createPost(postModel);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePost(String postId) async {
    try {
      // Note: Ideally verify ownership here or in security rules.
      // We assume security rules enforce it, or we check authorId before calling.
      // For repository, simply forwarding the call is okay,
      // but strictly we might fetch post -> checks owner -> delete.
      // We'll rely on Firestore Security Rules for "delete" permission.
      await remoteDataSource.deletePost(postId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> toggleLikePost(
    String postId,
    bool isLiked,
  ) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure.userNotFound);
      }

      await remoteDataSource.toggleLike(
        postId: postId,
        userId: user.uid,
        isLiked: isLiked,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addComment({
    required String postId,
    required String content,
  }) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure.userNotFound);
      }

      final commentModel = CommentModel(
        id: uuid.v4(),
        postId: postId,
        authorId: user.uid,
        content: content,
        createdAt: DateTime.now(),
      );

      await remoteDataSource.addComment(postId, commentModel);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Comment>>> getComments(
    String postId, {
    String? lastCommentId,
    int limit = 20,
  }) async {
    try {
      final dtos = await remoteDataSource.getComments(
        postId,
        lastCommentId,
        limit,
      );
      // dtos are CommentModels which extend Comment, so this is valid.
      // Ideally map to pure entity to strip any "model" specific logic if it existed.
      return Right(dtos);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Post>> getPost(String postId) async {
    try {
      final postModel = await remoteDataSource.getPost(postId);
      final user = firebaseAuth.currentUser;

      if (user != null) {
        final isLiked = await remoteDataSource.isPostLikedBy(postId, user.uid);
        return Right(postModel.copyWith(isLikedByMe: isLiked));
      }

      return Right(postModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
