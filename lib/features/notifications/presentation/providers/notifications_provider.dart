import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/usecases/get_notifications.dart';
import '../../domain/usecases/mark_notification_read.dart';
import '../../data/datasources/notifications_firestore_datasource.dart';
import '../../data/repositories/notifications_repository_impl.dart';

// REPOSITORIES & USECASES

final notificationsRepositoryProvider = Provider((ref) {
  final datasource = NotificationsFirestoreDatasource();
  return NotificationsRepositoryImpl(datasource);
});

final getNotificationsProvider = Provider((ref) {
  return GetNotifications(ref.watch(notificationsRepositoryProvider));
});

final markNotificationReadProvider = Provider((ref) {
  return MarkNotificationRead(ref.watch(notificationsRepositoryProvider));
});

// STATE

// Stream provider for the list of notifications
final notificationsStreamProvider =
    StreamProvider.autoDispose<List<AppNotification>>((ref) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return const Stream.empty();

      final getNotifications = ref.watch(getNotificationsProvider);
      return getNotifications(user.uid);
    });

// Controller to handle actions
class NotificationsController extends StateNotifier<AsyncValue<void>> {
  NotificationsController(this._markRead) : super(const AsyncValue.data(null));

  final MarkNotificationRead _markRead;

  Future<void> markAsRead(String notificationId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Optimistic update logic could be here if we cared about instant UI feedback before server confirms,
    // but Firestore streams usually update fast enough.

    // We don't set global loading state for a single item read, so we catch errors mostly.
    try {
      await _markRead(user.uid, notificationId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final notificationsControllerProvider =
    StateNotifierProvider<NotificationsController, AsyncValue<void>>((ref) {
      return NotificationsController(ref.watch(markNotificationReadProvider));
    });
