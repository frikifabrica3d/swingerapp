import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/follow_edge_model.dart';

/// Data source for social graph operations.
/// Uses batch writes to maintain consistency between following/followers edges
/// and user profile counters.
abstract class SocialGraphDataSource {
  Future<void> followUser(String fromUid, String toUid);
  Future<void> unfollowUser(String fromUid, String toUid);
  Future<bool> isFollowing(String fromUid, String toUid);
  Future<List<FollowEdgeModel>> listFollowing(
    String uid, {
    String? lastUid,
    int limit = 20,
  });
  Future<List<FollowEdgeModel>> listFollowers(
    String uid, {
    String? lastUid,
    int limit = 20,
  });
}

class SocialGraphFirestoreDataSource implements SocialGraphDataSource {
  final FirebaseFirestore _firestore;

  SocialGraphFirestoreDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> followUser(String fromUid, String toUid) async {
    try {
      final batch = _firestore.batch();

      // 1. Create following edge: users/{fromUid}/following/{toUid}
      final followingRef = _firestore
          .collection(FirestorePaths.users)
          .doc(fromUid)
          .collection('following')
          .doc(toUid);
      batch.set(followingRef, {'createdAt': FieldValue.serverTimestamp()});

      // 2. Create followers edge: users/{toUid}/followers/{fromUid}
      final followersRef = _firestore
          .collection(FirestorePaths.users)
          .doc(toUid)
          .collection('followers')
          .doc(fromUid);
      batch.set(followersRef, {'createdAt': FieldValue.serverTimestamp()});

      // 3. Increment followingCount for fromUser
      final fromUserRef =
          _firestore.collection(FirestorePaths.users).doc(fromUid);
      batch.update(fromUserRef, {'followingCount': FieldValue.increment(1)});

      // 4. Increment followersCount for toUser
      final toUserRef =
          _firestore.collection(FirestorePaths.users).doc(toUid);
      batch.update(toUserRef, {'followersCount': FieldValue.increment(1)});

      await batch.commit();
    } catch (e) {
      throw ServerException(message: 'Failed to follow user: $e');
    }
  }

  @override
  Future<void> unfollowUser(String fromUid, String toUid) async {
    try {
      final batch = _firestore.batch();

      // 1. Delete following edge: users/{fromUid}/following/{toUid}
      final followingRef = _firestore
          .collection(FirestorePaths.users)
          .doc(fromUid)
          .collection('following')
          .doc(toUid);
      batch.delete(followingRef);

      // 2. Delete followers edge: users/{toUid}/followers/{fromUid}
      final followersRef = _firestore
          .collection(FirestorePaths.users)
          .doc(toUid)
          .collection('followers')
          .doc(fromUid);
      batch.delete(followersRef);

      // 3. Decrement followingCount for fromUser
      final fromUserRef =
          _firestore.collection(FirestorePaths.users).doc(fromUid);
      batch.update(fromUserRef, {'followingCount': FieldValue.increment(-1)});

      // 4. Decrement followersCount for toUser
      final toUserRef =
          _firestore.collection(FirestorePaths.users).doc(toUid);
      batch.update(toUserRef, {'followersCount': FieldValue.increment(-1)});

      await batch.commit();
    } catch (e) {
      throw ServerException(message: 'Failed to unfollow user: $e');
    }
  }

  @override
  Future<bool> isFollowing(String fromUid, String toUid) async {
    try {
      final doc = await _firestore
          .collection(FirestorePaths.users)
          .doc(fromUid)
          .collection('following')
          .doc(toUid)
          .get();

      return doc.exists;
    } catch (e) {
      throw ServerException(message: 'Failed to check follow status: $e');
    }
  }

  @override
  Future<List<FollowEdgeModel>> listFollowing(
    String uid, {
    String? lastUid,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore
          .collection(FirestorePaths.users)
          .doc(uid)
          .collection('following')
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (lastUid != null) {
        final lastDoc = await _firestore
            .collection(FirestorePaths.users)
            .doc(uid)
            .collection('following')
            .doc(lastUid)
            .get();
        if (lastDoc.exists) {
          query = query.startAfterDocument(lastDoc);
        }
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => FollowEdgeModel.fromFirestore(
                doc.data() as Map<String, dynamic>,
                uid, // fromUid
                doc.id, // toUid
              ))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Failed to list following: $e');
    }
  }

  @override
  Future<List<FollowEdgeModel>> listFollowers(
    String uid, {
    String? lastUid,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore
          .collection(FirestorePaths.users)
          .doc(uid)
          .collection('followers')
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (lastUid != null) {
        final lastDoc = await _firestore
            .collection(FirestorePaths.users)
            .doc(uid)
            .collection('followers')
            .doc(lastUid)
            .get();
        if (lastDoc.exists) {
          query = query.startAfterDocument(lastDoc);
        }
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => FollowEdgeModel.fromFirestore(
                doc.data() as Map<String, dynamic>,
                doc.id, // fromUid
                uid, // toUid
              ))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Failed to list followers: $e');
    }
  }
}
