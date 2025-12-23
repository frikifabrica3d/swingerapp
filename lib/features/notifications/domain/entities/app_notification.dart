import 'package:equatable/equatable.dart';

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.targetId,
    required this.senderId,
    required this.createdAt,
    required this.isRead,
    this.senderName,
  });

  final String id;
  final String type; // 'match', 'message', 'like', 'comment'
  final String title;
  final String body;
  final String targetId;
  final String senderId;
  final DateTime createdAt;
  final bool isRead;
  final String? senderName;

  @override
  List<Object?> get props => [
    id,
    type,
    title,
    body,
    targetId,
    senderId,
    createdAt,
    isRead,
    senderName,
  ];
}
