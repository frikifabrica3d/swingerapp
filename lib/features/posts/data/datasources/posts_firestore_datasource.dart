import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';

abstract class PostsFirestoreDataSource {
  Future<void> createPost(PostModel post);
  Future<void> deletePost(String postId);
  Future<void> toggleLike({
    required String postId,
    required String userId,
    required bool isLiked,
  });
  Future<void> addComment(String postId, CommentModel comment);
  Future<List<CommentModel>> getComments(
    String postId,
    String? lastCommentId,
    int limit,
  );
  Future<PostModel> getPost(String postId);
  Future<bool> isPostLikedBy(String postId, String userId);
}

class PostsFirestoreDataSourceImpl implements PostsFirestoreDataSource {
  final FirebaseFirestore _firestore;

  PostsFirestoreDataSourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> createPost(PostModel post) async {
    try {
      await _firestore
          .collection(FirestorePaths.posts)
          .doc(post.id)
          .set(post.toJson());
    } catch (e) {
      throw ServerException(message: 'Failed to create post: $e');
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    try {
      await _firestore.collection(FirestorePaths.posts).doc(postId).delete();
    } catch (e) {
      throw ServerException(message: 'Failed to delete post: $e');
    }
  }

  @override
  Future<void> toggleLike({
    required String postId,
    required String userId,
    required bool isLiked,
  }) async {
    final postRef = _firestore.collection(FirestorePaths.posts).doc(postId);
    final likeRef = _firestore
        .collection(FirestorePaths.postLikes(postId))
        .doc(userId);

    try {
      await _firestore.runTransaction((transaction) async {
        final postSnapshot = await transaction.get(postRef);
        if (!postSnapshot.exists) {
          throw const ServerException(message: 'Post not found');
        }

        if (isLiked) {
          transaction.set(likeRef, {'createdAt': FieldValue.serverTimestamp()});
          transaction.update(postRef, {'likeCount': FieldValue.increment(1)});
        } else {
          transaction.delete(likeRef);
          transaction.update(postRef, {'likeCount': FieldValue.increment(-1)});
        }
      });
    } catch (e) {
      throw ServerException(message: 'Failed to toggle like: $e');
    }
  }

  @override
  Future<void> addComment(String postId, CommentModel comment) async {
    final postRef = _firestore.collection(FirestorePaths.posts).doc(postId);
    final commentRef = _firestore
        .collection(FirestorePaths.postComments(postId))
        .doc(comment.id);

    try {
      await _firestore.runTransaction((transaction) async {
        final postSnapshot = await transaction.get(postRef);
        if (!postSnapshot.exists) {
          throw const ServerException(message: 'Post not found');
        }

        transaction.set(commentRef, comment.toJson());
        transaction.update(postRef, {'commentCount': FieldValue.increment(1)});
      });
    } catch (e) {
      throw ServerException(message: 'Failed to add comment: $e');
    }
  }

  @override
  Future<List<CommentModel>> getComments(
    String postId,
    String? lastCommentId,
    int limit,
  ) async {
    try {
      Query query = _firestore
          .collection(FirestorePaths.postComments(postId))
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (lastCommentId != null) {
        final lastDoc = await _firestore
            .collection(FirestorePaths.postComments(postId))
            .doc(lastCommentId)
            .get();
        if (lastDoc.exists) {
          query = query.startAfterDocument(lastDoc);
        }
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map(
            (doc) => CommentModel.fromJson(
              doc.data() as Map<String, dynamic>,
              doc.id,
              postId,
            ),
          )
          .toList();
    } catch (e) {
      throw ServerException(message: 'Failed to get comments: $e');
    }
  }

  @override
  Future<PostModel> getPost(String postId) async {
    try {
      final doc = await _firestore
          .collection(FirestorePaths.posts)
          .doc(postId)
          .get();
      if (!doc.exists) throw const ServerException(message: 'Post not found');
      return PostModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    } catch (e) {
      throw ServerException(message: 'Failed to get post: $e');
    }
  }

  @override
  Future<bool> isPostLikedBy(String postId, String userId) async {
    try {
      final doc = await _firestore
          .collection(FirestorePaths.postLikes(postId))
          .doc(userId)
          .get();
      return doc.exists;
    } catch (e) {
      throw ServerException(message: 'Failed to check like status: $e');
    }
  }
}
