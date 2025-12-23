import '../entities/app_notification.dart';
import '../repositories/notifications_repository.dart';

class GetNotifications {
  GetNotifications(this._repository);

  final NotificationsRepository _repository;

  Stream<List<AppNotification>> call(String uid) {
    return _repository.getNotifications(uid);
  }
}
