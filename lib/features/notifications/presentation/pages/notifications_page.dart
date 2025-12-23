import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/empty_state.dart';
import '../providers/notifications_provider.dart';
import '../widgets/notification_item.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones')),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none,
              title: 'Sin notificaciones',
              message: 'Aquí verás tus matches y mensajes nuevos.',
            );
          }

          return ListView.separated(
            itemCount: notifications.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return NotificationItem(
                notification: notification,
                onTap: () async {
                  // 1. Mark as read
                  if (!notification.isRead) {
                    ref
                        .read(notificationsControllerProvider.notifier)
                        .markAsRead(notification.id);
                  }

                  // 2. Navigate based on type
                  if (notification.type == 'match' ||
                      notification.type == 'message') {
                    // Navigate to Match/Chat details
                    // We use 'chatThread' as defined in AppRouter
                    // We assume targetId is the matchId
                    context.pushNamed(
                      'chatThread',
                      pathParameters: {'chatId': notification.targetId},
                    );
                  }
                  // Handle other types if needed
                },
              );
            },
          );
        },
        error: (err, st) => ErrorState(
          message: 'Error cargando notificaciones',
          onRetry: () => ref.refresh(notificationsStreamProvider),
        ),
        loading: () => const LoadingState(),
      ),
    );
  }
}
