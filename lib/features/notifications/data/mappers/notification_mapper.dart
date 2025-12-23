import '../../domain/entities/app_notification.dart';
import '../models/notification_model.dart';

class NotificationMapper {
  static AppNotification toEntity(NotificationModel model) {
    return AppNotification(
      id: model.id,
      type: model.type,
      title: model.title,
      body: model.body,
      targetId: model.targetId,
      senderId: model.senderId,
      createdAt: model.createdAt,
      isRead: model.read,
      senderName: model.senderName,
    );
  }
}
