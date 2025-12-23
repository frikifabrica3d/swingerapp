import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/comment.dart';
import '../repositories/posts_repository.dart';

class GetComments {
  final PostsRepository repository;

  GetComments(this.repository);

  Future<Either<Failure, List<Comment>>> call(
    String postId, {
    String? lastCommentId,
    int limit = 20,
  }) {
    return repository.getComments(
      postId,
      lastCommentId: lastCommentId,
      limit: limit,
    );
  }
}
