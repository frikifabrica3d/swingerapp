import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firestore_paths.dart';
import '../models/match_model.dart';

class MatchesFirestoreDatasource {
  MatchesFirestoreDatasource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<MatchModel>> getMatches({
    required String userId,
    int limit = 20,
    String? cursor,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection(FirestorePaths.matches)
          .where('participants', arrayContains: userId)
          .orderBy('lastMessageAt', descending: true)
          .limit(limit);

      if (cursor != null) {
        final cursorDoc = await _firestore
            .collection(FirestorePaths.matches)
            .doc(cursor)
            .get();
        if (cursorDoc.exists) {
          query = query.startAfterDocument(cursorDoc);
        }
      }

      final snapshot = await query.get();

      return snapshot.docs.map((doc) => MatchModel.fromFirestore(doc)).toList();
    } catch (e) {
      // TODO: Log error properly
      return [];
    }
  }

  Future<MatchModel?> getMatchBetween({
    required String userId1,
    required String userId2,
  }) async {
    try {
      final matchId = FirestorePaths.symmetricId(userId1, userId2);
      final doc = await _firestore
          .collection(FirestorePaths.matches)
          .doc(matchId)
          .get();

      if (!doc.exists) return null;
      return MatchModel.fromFirestore(doc);
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteMatch(String matchId) async {
    await _firestore.collection(FirestorePaths.matches).doc(matchId).delete();
  }
}
