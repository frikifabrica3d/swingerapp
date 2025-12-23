import '../repositories/notifications_repository.dart';

class MarkNotificationRead {
  MarkNotificationRead(this._repository);

  final NotificationsRepository _repository;

  Future<void> call(String uid, String notificationId) async {
    return _repository.markAsRead(uid, notificationId);
  }
}
