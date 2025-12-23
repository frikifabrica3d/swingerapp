import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_firestore_datasource.dart';
import '../mappers/notification_mapper.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl(this._datasource);

  final NotificationsFirestoreDatasource _datasource;

  @override
  Stream<List<AppNotification>> getNotifications(String uid, {int limit = 50}) {
    return _datasource.getNotifications(uid, limit: limit).map((models) {
      return models.map(NotificationMapper.toEntity).toList();
    });
  }

  @override
  Future<void> markAsRead(String uid, String notificationId) async {
    return _datasource.markAsRead(uid, notificationId);
  }

  @override
  Future<void> markAllAsRead(String uid) async {
    return _datasource.markAllAsRead(uid);
  }
}
