import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../posts/domain/entities/post.dart';

abstract class FeedRepository {
  Future<Either<Failure, List<Post>>> getHomeFeed({
    String? lastPostId,
    int limit = 10,
  });
}
