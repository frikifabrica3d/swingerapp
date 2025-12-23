import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../../posts/domain/entities/post.dart';
import '../../../posts/data/datasources/posts_firestore_datasource.dart';
import '../datasources/feed_datasource.dart';
import '../../domain/repositories/feed_repository.dart';

class FeedRepositoryImpl implements FeedRepository {
  final FeedDataSource remoteDataSource;
  final FirebaseAuth firebaseAuth;
  final PostsFirestoreDataSource postsDataSource;

  FeedRepositoryImpl({
    required this.remoteDataSource,
    required this.postsDataSource,
    FirebaseAuth? firebaseAuth,
  }) : firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Future<Either<Failure, List<Post>>> getHomeFeed({
    String? lastPostId,
    int limit = 10,
  }) async {
    try {
      final postModels = await remoteDataSource.getHomeFeed(
        lastPostId: lastPostId,
        limit: limit,
      );

      final user = firebaseAuth.currentUser;
      // If user not logged in, just return posts.
      if (user == null) {
        // Entities are valid even if Models are subclasses.
        return Right(postModels);
      }

      // Check likes for each post (Parallel)
      final postsWithLikes = await Future.wait(
        postModels.map((model) async {
          final isLiked = await postsDataSource.isPostLikedBy(
            model.id,
            user.uid,
          );
          return model.copyWith(isLikedByMe: isLiked);
        }),
      );

      return Right(postsWithLikes);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
