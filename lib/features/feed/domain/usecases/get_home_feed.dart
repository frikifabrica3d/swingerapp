import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../posts/domain/entities/post.dart';
import '../repositories/feed_repository.dart';

class GetHomeFeed {
  final FeedRepository repository;

  GetHomeFeed(this.repository);

  Future<Either<Failure, List<Post>>> call({
    String? lastPostId,
    int limit = 10,
  }) {
    return repository.getHomeFeed(lastPostId: lastPostId, limit: limit);
  }
}
