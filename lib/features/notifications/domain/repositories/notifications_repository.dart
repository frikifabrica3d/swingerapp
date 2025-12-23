import '../entities/app_notification.dart';

abstract class NotificationsRepository {
  Stream<List<AppNotification>> getNotifications(String uid, {int limit = 50});

  Future<void> markAsRead(String uid, String notificationId);

  Future<void> markAllAsRead(String uid);
}
