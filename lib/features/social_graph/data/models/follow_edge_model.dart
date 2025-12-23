import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/follow_edge.dart';

/// Firestore model for FollowEdge.
/// Maps between Firestore documents and domain entities.
class FollowEdgeModel {
  const FollowEdgeModel({
    required this.fromUid,
    required this.toUid,
    required this.createdAt,
  });

  final String fromUid;
  final String toUid;
  final DateTime createdAt;

  /// Convert to domain entity
  FollowEdge toEntity() {
    return FollowEdge(
      fromUid: fromUid,
      toUid: toUid,
      createdAt: createdAt,
    );
  }

  /// Create from domain entity
  factory FollowEdgeModel.fromEntity(FollowEdge entity) {
    return FollowEdgeModel(
      fromUid: entity.fromUid,
      toUid: entity.toUid,
      createdAt: entity.createdAt,
    );
  }

  /// Create from Firestore document
  factory FollowEdgeModel.fromFirestore(
    Map<String, dynamic> data,
    String fromUid,
    String toUid,
  ) {
    return FollowEdgeModel(
      fromUid: fromUid,
      toUid: toUid,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Convert to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
