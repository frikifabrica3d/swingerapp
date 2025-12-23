import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firestore_paths.dart';
import '../models/chat_message_model.dart';

class ChatFirestoreDatasource {
  ChatFirestoreDatasource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<ChatMessageModel>> getMessages({
    required String matchId,
    int limit = 50,
  }) {
    return _firestore
        .collection(FirestorePaths.matches)
        .doc(matchId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ChatMessageModel.fromFirestore(doc))
              .toList();
        });
  }

  Future<void> sendMessage({
    required String matchId,
    required String text,
    required String senderId,
  }) async {
    final messageData = {
      'senderId': senderId,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
      'readBy': [senderId],
    };

    await _firestore
        .collection(FirestorePaths.matches)
        .doc(matchId)
        .collection('messages')
        .add(messageData);
  }

  Future<void> markRead({
    required String matchId,
    required String userId,
  }) async {
    // Add user to 'readBy' array in the MATCH document
    await _firestore.collection(FirestorePaths.matches).doc(matchId).update({
      'readBy': FieldValue.arrayUnion([userId]),
    });
  }
}
