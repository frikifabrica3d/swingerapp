// =============================================================================
// SWIPE MODEL
// =============================================================================
// Data layer model for Firestore serialization.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/swipe.dart';

/// Firestore model for swipes.
class SwipeModel {
  const SwipeModel({
    required this.fromUid,
    required this.toUid,
    required this.direction,
    required this.createdAt,
    this.source = 'discovery',
    this.metadata,
  });

  final String fromUid;
  final String toUid;
  final String direction;
  final DateTime createdAt;
  final String source;
  final Map<String, dynamic>? metadata;

  // ===========================================================================
  // FIRESTORE SERIALIZATION
  // ===========================================================================

  /// Create from Firestore document
  /// Document ID is the targetUid in subcollection pattern
  factory SwipeModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String ownerUid,
  ) {
    final data = doc.data()!;
    return SwipeModel(
      fromUid: ownerUid,
      toUid: doc.id, // In subcollection, doc ID = target
      direction: data['direction'] as String? ?? 'nope',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      source: data['source'] as String? ?? 'discovery',
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Create from raw map
  factory SwipeModel.fromMap(
    String docId,
    Map<String, dynamic> data,
    String ownerUid,
  ) {
    return SwipeModel(
      fromUid: ownerUid,
      toUid: docId,
      direction: data['direction'] as String? ?? 'nope',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      source: data['source'] as String? ?? 'discovery',
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Convert to Firestore map for writing
  Map<String, dynamic> toFirestore() {
    return {
      'direction': direction,
      'createdAt': FieldValue.serverTimestamp(),
      'source': source,
      if (metadata != null) 'metadata': metadata,
    };
  }

  /// Convert to Firestore map with explicit timestamp (for updates)
  Map<String, dynamic> toFirestoreWithTimestamp() {
    return {
      'direction': direction,
      'createdAt': Timestamp.fromDate(createdAt),
      'source': source,
      if (metadata != null) 'metadata': metadata,
    };
  }

  // ===========================================================================
  // HELPERS
  // ===========================================================================

  /// Get SwipeDirection enum
  SwipeDirection get directionEnum => SwipeDirectionX.fromValue(direction);

  /// Get SwipeSource enum
  SwipeSource get sourceEnum => SwipeSourceX.fromValue(source);

  /// Whether this is a positive swipe
  bool get isPositive => direction == 'like' || direction == 'superlike';

  @override
  String toString() =>
      'SwipeModel(from: $fromUid, to: $toUid, dir: $direction)';
}
