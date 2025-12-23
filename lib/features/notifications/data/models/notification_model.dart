import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.targetId,
    required this.senderId,
    required this.createdAt,
    required this.read,
    this.senderName,
  });

  final String id;
  final String type;
  final String title;
  final String body;
  final String targetId;
  final String senderId;
  final DateTime createdAt;
  final bool read;
  final String? senderName;

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    // Handle timestamp properly
    final created = data['createdAt'];
    DateTime date;
    if (created is Timestamp) {
      date = created.toDate();
    } else {
      date = DateTime.now(); // Fallback
    }

    return NotificationModel(
      id: doc.id,
      type: data['type'] ?? 'unknown',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      targetId: data['targetId'] ?? '',
      senderId: data['senderId'] ?? '',
      createdAt: date,
      read: data['read'] ?? false,
      senderName: data['senderName'],
    );
  }
}
