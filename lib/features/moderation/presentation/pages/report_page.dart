import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/moderation_provider.dart';

class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({
    super.key,
    required this.targetId,
    required this.type, // 'user' or 'post' or 'message'
  });

  final String targetId;
  final String type;

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  final _reasonController = TextEditingController();
  String? _selectedReason;
  bool _isSubmitting = false;

  final Map<String, List<String>> _reasonsByType = {
    'user': [
      'Perfil falso / Spam',
      'Acoso o intimidación',
      'Contenido inapropiado',
      'Menor de edad',
      'Otro',
    ],
    'post': [
      'Contenido sexual explícito sin etiquetar',
      'Violencia',
      'Discurso de odio',
      'Spam',
      'Otro',
    ],
    'message': ['Acoso', 'Spam / Estafa', 'Contenido ofensivo', 'Otro'],
  };

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedReason == null) return;

    setState(() => _isSubmitting = true);

    try {
      await ref
          .read(moderationControllerProvider.notifier)
          .report(
            targetId: widget.targetId,
            type: widget.type,
            reason: _selectedReason!,
            description: _reasonController.text.trim(),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reporte enviado. Gracias por ayudar.')),
        );
        context.pop(); // Go back
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al enviar reporte: $e')));
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reasons = _reasonsByType[widget.type] ?? _reasonsByType['user']!;

    return Scaffold(
      appBar: AppBar(title: const Text('Reportar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Por qué quieres reportar esto?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ...reasons.map(
              (r) => RadioListTile<String>(
                title: Text(r),
                value: r,
                groupValue: _selectedReason,
                onChanged: (val) => setState(() => _selectedReason = val),
              ),
            ),
            if (_selectedReason == 'Otro') ...[
              const SizedBox(height: 16),
              TextField(
                controller: _reasonController,
                decoration: const InputDecoration(
                  labelText: 'Danos más detalles (opcional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _selectedReason == null || _isSubmitting
                    ? null
                    : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Enviar reporte'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
