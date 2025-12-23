import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/swipe_match.dart';

class SwipeMatchModel extends SwipeMatch {
  const SwipeMatchModel({
    required super.id,
    required super.participants,
    required super.createdAt,
    super.lastMessage,
    super.lastMessageTime,
    super.readBy,
  });

  factory SwipeMatchModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return SwipeMatchModel(
      id: doc.id,
      participants: List<String>.from(data['participants'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastMessage: data['lastMessage'] as String?,
      lastMessageTime: (data['lastMessageAt'] as Timestamp?)?.toDate(),
      readBy: List<String>.from(data['readBy'] ?? []),
    );
  }
}
