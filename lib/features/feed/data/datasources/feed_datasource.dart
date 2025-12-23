import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../posts/data/models/post_model.dart';

abstract class FeedDataSource {
  Future<List<PostModel>> getHomeFeed({String? lastPostId, int limit = 10});
}

class FeedDataSourceImpl implements FeedDataSource {
  final FirebaseFirestore _firestore;

  FeedDataSourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<PostModel>> getHomeFeed({
    String? lastPostId,
    int limit = 10,
  }) async {
    try {
      Query query = _firestore
          .collection(FirestorePaths.posts)
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (lastPostId != null) {
        final lastDoc = await _firestore
            .collection(FirestorePaths.posts)
            .doc(lastPostId)
            .get();
        if (lastDoc.exists) {
          query = query.startAfterDocument(lastDoc);
        }
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map(
            (doc) =>
                PostModel.fromJson(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      throw ServerException(message: 'Failed to fetch feed: $e');
    }
  }
}
