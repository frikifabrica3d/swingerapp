import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/empty_state.dart';
import '../providers/moderation_provider.dart';

class BlockedUsersPage extends ConsumerWidget {
  const BlockedUsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blockedListAsync = ref.watch(blockedUsersStreamProvider);
    // Listen to controller actions for failures
    ref.listen(moderationControllerProvider, (_, state) {
      if (state.hasError) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${state.error}')));
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios bloqueados')),
      body: blockedListAsync.when(
        data: (users) {
          if (users.isEmpty) {
            return const EmptyState(
              icon: Icons.block,
              title: 'Nadie por aquí',
              message: 'Tu lista de bloqueados está vacía.',
            );
          }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final blocked = users[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_off)),
                title: Text('Usuario ${blocked.uid.substring(0, 5)}...'),
                subtitle: Text(
                  'Bloqueado el ${_formatDate(blocked.blockedAt)}',
                ),
                trailing: TextButton(
                  onPressed: () async {
                    // Confirm unblock
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('¿Desbloquear?'),
                        content: const Text(
                          'Este usuario podrá volver a ver tu perfil y contactarte.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Desbloquear'),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      ref
                          .read(moderationControllerProvider.notifier)
                          .unblock(blocked.uid);
                    }
                  },
                  child: const Text('Desbloquear'),
                ),
              );
            },
          );
        },
        error: (err, st) => ErrorState(
          message: 'Error cargando bloqueados',
          onRetry: () => ref.refresh(blockedUsersStreamProvider),
        ),
        loading: () => const LoadingState(),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
