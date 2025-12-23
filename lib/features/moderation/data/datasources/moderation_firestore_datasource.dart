import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/blocked_user_model.dart';

class ModerationFirestoreDatasource {
  ModerationFirestoreDatasource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<BlockedUserModel>> getBlockedUsers(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('blocks')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => BlockedUserModel.fromFirestore(doc))
              .toList();
        });
  }

  Future<void> blockUser({
    required String myUid,
    required String targetUid,
  }) async {
    // 1. Create block document in users/{myUid}/blocks/{targetUid}
    await _firestore
        .collection('users')
        .doc(myUid)
        .collection('blocks')
        .doc(targetUid)
        .set({
          'blockedBy': myUid,
          'blockedUid': targetUid,
          'createdAt': FieldValue.serverTimestamp(),
        });

    // 2. (Optional but recommended) Soft-delete or update relationship in other collections
    // This is often handled by Cloud Functions to ensure clean-up (remove matches, hide chats)
    // Here we stick to the block primitive requested.
    // However, if we want immediate effect without cloud functions, we might want to do more.
    // The prompt asked for "Discovery: no mostrar... Chat: impedir..."
    // This is mostly handled by "filtered lists" on client side using the blocked list.
  }

  Future<void> unblockUser({
    required String myUid,
    required String targetUid,
  }) async {
    await _firestore
        .collection('users')
        .doc(myUid)
        .collection('blocks')
        .doc(targetUid)
        .delete();
  }

  Future<void> reportContent({
    required String myUid,
    required String targetId,
    required String type,
    required String reason,
    String? description,
  }) async {
    await _firestore.collection('reports').add({
      'reportedBy': myUid,
      'targetId': targetId,
      'type': type,
      'reason': reason,
      'description': description,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
    });
  }

  Future<Set<String>> getBlockedIds({required String userId}) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('blocks')
        .get();
    return snapshot.docs.map((doc) => doc.id).toSet();
  }
}
