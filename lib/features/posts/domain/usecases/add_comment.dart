import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/posts_repository.dart';

class AddComment {
  final PostsRepository repository;

  AddComment(this.repository);

  Future<Either<Failure, void>> call({
    required String postId,
    required String content,
  }) {
    return repository.addComment(postId: postId, content: content);
  }
}
