import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/posts_repository.dart';

class CreatePost {
  final PostsRepository repository;

  CreatePost(this.repository);

  Future<Either<Failure, void>> call({
    required String content,
    List<String>? mediaUrls,
  }) {
    return repository.createPost(content: content, mediaUrls: mediaUrls);
  }
}
