import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/post.dart';
import '../entities/comment.dart';

abstract class PostsRepository {
  Future<Either<Failure, void>> createPost({
    required String content,
    List<String>? mediaUrls,
  });

  Future<Either<Failure, void>> deletePost(String postId);

  Future<Either<Failure, void>> toggleLikePost(String postId, bool isLiked);

  Future<Either<Failure, void>> addComment({
    required String postId,
    required String content,
  });

  Future<Either<Failure, List<Comment>>> getComments(
    String postId, {
    String? lastCommentId,
    int limit = 20,
  });

  Future<Either<Failure, Post>> getPost(String postId);
}
