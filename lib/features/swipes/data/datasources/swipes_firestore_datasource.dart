// =============================================================================
// SWIPES FIRESTORE DATASOURCE
// =============================================================================
// Data layer datasource for swipe operations with Firestore.
// Uses subcollection pattern: users/{uid}/swipes/{targetUid}
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../models/swipe_model.dart';

/// Result types for swipe datasource operations
sealed class SwipeDatasourceResult<T> {
  const SwipeDatasourceResult();
}

class SwipeDatasourceSuccess<T> extends SwipeDatasourceResult<T> {
  const SwipeDatasourceSuccess(this.data, {this.isMatch = false, this.matchId});
  final T data;
  final bool isMatch;
  final String? matchId;
}

class SwipeDatasourceError<T> extends SwipeDatasourceResult<T> {
  const SwipeDatasourceError(this.message, {this.code});
  final String message;
  final String? code;
}

/// Firestore datasource for swipe operations.
class SwipesFirestoreDatasource {
  SwipesFirestoreDatasource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // ===========================================================================
  // CORE OPERATIONS
  // ===========================================================================

  /// Record a swipe action.
  /// Document ID = targetUid for idempotency.
  Future<SwipeDatasourceResult<SwipeModel>> sendSwipe({
    required String fromUid,
    required String toUid,
    required SwipeModel swipe,
  }) async {
    try {
      // Write swipe to subcollection
      final swipeRef = _firestore
          .collection(FirestorePaths.users)
          .doc(fromUid)
          .collection('swipes')
          .doc(toUid);

      await swipeRef.set(swipe.toFirestore());

      // Check for mutual like (match)
      bool isMatch = false;
      String? matchId;

      if (swipe.isPositive) {
        final mutualSwipe = await _getMutualSwipe(fromUid, toUid);
        if (mutualSwipe != null && mutualSwipe.isPositive) {
          isMatch = true;
          matchId = await _createMatch(fromUid, toUid);
        }
      }

      return SwipeDatasourceSuccess(swipe, isMatch: isMatch, matchId: matchId);
    } on FirebaseException catch (e) {
      return SwipeDatasourceError(
        e.message ?? 'Error al guardar swipe',
        code: e.code,
      );
    } catch (e) {
      return SwipeDatasourceError('Error inesperado: $e');
    }
  }

  /// Delete a swipe (undo).
  Future<SwipeDatasourceResult<void>> deleteSwipe({
    required String fromUid,
    required String toUid,
  }) async {
    try {
      await _firestore
          .collection(FirestorePaths.users)
          .doc(fromUid)
          .collection('swipes')
          .doc(toUid)
          .delete();

      return const SwipeDatasourceSuccess(null);
    } on FirebaseException catch (e) {
      return SwipeDatasourceError(
        e.message ?? 'Error al deshacer swipe',
        code: e.code,
      );
    } catch (e) {
      return SwipeDatasourceError('Error inesperado: $e');
    }
  }

  /// Get a specific swipe if it exists.
  Future<SwipeModel?> getSwipe({
    required String fromUid,
    required String toUid,
  }) async {
    try {
      final doc = await _firestore
          .collection(FirestorePaths.users)
          .doc(fromUid)
          .collection('swipes')
          .doc(toUid)
          .get();

      if (!doc.exists) return null;

      return SwipeModel.fromFirestore(doc, fromUid);
    } catch (e) {
      return null;
    }
  }

  /// Get all swiped user IDs for the current user.
  /// Used to exclude from discovery.
  Future<Set<String>> getSwipedIds({required String userId}) async {
    try {
      final snapshot = await _firestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .collection('swipes')
          .get();

      return snapshot.docs.map((doc) => doc.id).toSet();
    } catch (e) {
      return {};
    }
  }

  /// Get swipe history for user.
  Future<List<SwipeModel>> getSwipeHistory({
    required String userId,
    String? direction,
    int limit = 50,
    String? cursor,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .collection('swipes')
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (direction != null) {
        query = query.where('direction', isEqualTo: direction);
      }

      if (cursor != null) {
        final cursorDoc = await _firestore
            .collection(FirestorePaths.users)
            .doc(userId)
            .collection('swipes')
            .doc(cursor)
            .get();
        if (cursorDoc.exists) {
          query = query.startAfterDocument(cursorDoc);
        }
      }

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => SwipeModel.fromFirestore(doc, userId))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // ===========================================================================
  // MATCH DETECTION
  // ===========================================================================

  /// Check if target has swiped positively on current user.
  Future<SwipeModel?> _getMutualSwipe(String userId, String targetId) async {
    try {
      final doc = await _firestore
          .collection(FirestorePaths.users)
          .doc(targetId)
          .collection('swipes')
          .doc(userId)
          .get();

      if (!doc.exists) return null;

      return SwipeModel.fromFirestore(doc, targetId);
    } catch (e) {
      return null;
    }
  }

  /// Check if two users have matched.
  Future<bool> checkMutualLike({
    required String userId1,
    required String userId2,
  }) async {
    // Check if user1 liked user2
    final swipe1 = await getSwipe(fromUid: userId1, toUid: userId2);
    if (swipe1 == null || !swipe1.isPositive) return false;

    // Check if user2 liked user1
    final swipe2 = await getSwipe(fromUid: userId2, toUid: userId1);
    if (swipe2 == null || !swipe2.isPositive) return false;

    return true;
  }

  /// Create a match document.
  Future<String?> _createMatch(String userId1, String userId2) async {
    try {
      // Use symmetric ID for match (sorted)
      final matchId = FirestorePaths.symmetricId(userId1, userId2);

      final matchRef = _firestore
          .collection(FirestorePaths.matches)
          .doc(matchId);

      // Check if match already exists
      final existing = await matchRef.get();
      if (existing.exists) {
        return matchId;
      }

      // Create match
      await matchRef.set({
        'participants': [userId1, userId2],
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': null,
        'lastMessageAt': null,
      });

      return matchId;
    } catch (e) {
      // Match creation is best-effort
      return null;
    }
  }

  // ===========================================================================
  // LIKES RECEIVED (Premium Feature)
  // ===========================================================================

  /// Get users who have liked the current user.
  /// Uses collection group query on 'swipes' subcollection.
  /// Requires Firestore index: swipes - toUid ASC, direction ASC, createdAt DESC
  Future<List<SwipeModel>> getLikesReceived({
    required String userId,
    int limit = 50,
  }) async {
    try {
      // Collection group query to find all swipes where toUid == current user
      // and direction is positive (like or superlike)
      final snapshot = await _firestore
          .collectionGroup('swipes')
          .where('toUid', isEqualTo: userId)
          .where('direction', whereIn: ['like', 'superlike'])
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        // Extract fromUid from the parent path
        // Path: users/{fromUid}/swipes/{toUid}
        final pathSegments = doc.reference.path.split('/');
        final fromUid = pathSegments[1]; // users/{fromUid}
        return SwipeModel.fromFirestore(doc, fromUid);
      }).toList();
    } catch (e) {
      // Collection group query might fail if index not created
      // Log and return empty list
      return [];
    }
  }
}
