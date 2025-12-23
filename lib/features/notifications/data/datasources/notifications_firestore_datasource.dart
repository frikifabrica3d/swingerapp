import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firestore_paths.dart';
import '../models/notification_model.dart';

class NotificationsFirestoreDatasource {
  NotificationsFirestoreDatasource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<NotificationModel>> getNotifications(
    String uid, {
    int limit = 50,
  }) {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => NotificationModel.fromFirestore(doc))
              .toList();
        });
  }

  Future<void> markAsRead(String uid, String notificationId) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection('notifications')
        .doc(notificationId)
        .update({'read': true});
  }

  Future<void> markAllAsRead(String uid) async {
    // This is a batch operation potentially.
    // For simplicity with Firestore, we usually only fetch unread and batch update them.
    // Or we do it client side one by one or in chunks.
    // Let's implement a simple batch for up to 500 latest.

    final batch = _firestore.batch();
    final snapshot = await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection('notifications')
        .where('read', isEqualTo: false)
        .limit(500)
        .get();

    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'read': true});
    }

    if (snapshot.docs.isNotEmpty) {
      await batch.commit();
    }
  }
}
