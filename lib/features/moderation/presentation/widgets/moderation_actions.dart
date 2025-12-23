import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ModerationActions {
  static void showReportDialog(
    BuildContext context, {
    required String targetId,
    required String type, // 'user', 'post', 'message'
  }) {
    // Navigate to full page for reporting to have more space
    context.pushNamed(
      'report',
      pathParameters: {'targetId': targetId},
      queryParameters: {'type': type},
    );
  }

  static Future<bool> showBlockDialog(
    BuildContext context, {
    required String name,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('¿Bloquear a $name?'),
            content: const Text(
              'No verán tu perfil ni podrán contactarte. Tampoco verás su contenido. Esta acción es reversible desde Ajustes.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Bloquear'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
