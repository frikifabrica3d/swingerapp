import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/posts_repository.dart';

class ToggleLikePost {
  final PostsRepository repository;

  ToggleLikePost(this.repository);

  Future<Either<Failure, void>> call(String postId, bool isLiked) {
    return repository.toggleLikePost(postId, isLiked);
  }
}
