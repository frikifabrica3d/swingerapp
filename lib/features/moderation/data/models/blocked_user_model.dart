import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/blocked_user.dart';

class BlockedUserModel extends BlockedUser {
  const BlockedUserModel({required super.uid, required super.blockedAt});

  factory BlockedUserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    // Depending on schema:
    // users/{uid}/blocks/{blockedUid}
    // we use blockedUid as ID.

    final created = data['createdAt'];
    DateTime date;
    if (created is Timestamp) {
      date = created.toDate();
    } else {
      date = DateTime.now();
    }

    return BlockedUserModel(uid: data['blockedUid'] ?? doc.id, blockedAt: date);
  }
}
