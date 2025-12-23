import 'package:equatable/equatable.dart';

/// Represents a follow relationship between two users.
/// Pure Dart entity - no dependencies.
class FollowEdge extends Equatable {
  const FollowEdge({
    required this.fromUid,
    required this.toUid,
    required this.createdAt,
  });

  /// The user who is following (follower)
  final String fromUid;

  /// The user being followed (target)
  final String toUid;

  /// When the follow relationship was created
  final DateTime createdAt;

  @override
  List<Object?> get props => [fromUid, toUid, createdAt];

  FollowEdge copyWith({
    String? fromUid,
    String? toUid,
    DateTime? createdAt,
  }) {
    return FollowEdge(
      fromUid: fromUid ?? this.fromUid,
      toUid: toUid ?? this.toUid,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'FollowEdge($fromUid -> $toUid)';
}
