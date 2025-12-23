import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.readBy = const [],
  });

  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final List<String> readBy;

  bool isMe(String myUid) => senderId == myUid;

  bool isReadBy(String userId) => readBy.contains(userId);

  @override
  List<Object?> get props => [id, senderId, text, createdAt, readBy];
}
