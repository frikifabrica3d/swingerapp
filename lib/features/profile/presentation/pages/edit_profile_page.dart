import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../providers/my_profile_provider.dart';
import '../providers/profile_controller.dart';

/// Edit Profile page - Allows user to edit their profile information.
/// Provides form to update fullName and bio.
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _bioController = TextEditingController();

  bool _hasChanges = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Controllers change listeners
    _fullNameController.addListener(_onFieldChanged);
    _bioController.addListener(_onFieldChanged);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    if (!_hasChanges) {
      setState(() {
        _hasChanges = true;
      });
    }
  }

  void _initializeFields(String fullName, String? bio) {
    if (!_isInitialized) {
      _fullNameController.text = fullName;
      _bioController.text = bio ?? '';
      _isInitialized = true;
    }
  }

  Future<void> _saveChanges() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check if there are actual changes
    if (!_hasChanges) {
      context.pop();
      return;
    }

    // Get trimmed values
    final fullName = _fullNameController.text.trim();
    final bio = _bioController.text.trim();

    // Call controller to update profile
    final controller = ref.read(profileControllerProvider.notifier);
    final success = await controller.updateProfile(
      fullName: fullName.isNotEmpty ? fullName : null,
      bio: bio.isNotEmpty ? bio : null,
    );

    // Handle result
    if (!mounted) return;

    if (success) {
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perfil actualizado correctamente'),
          backgroundColor: Colors.green,
        ),
      );

      // Invalidate profile to refresh
      ref.invalidate(myProfileProvider);

      // Navigate back
      context.pop();
    } else {
      // Error is shown in the UI via controller state
      // Just show a snackbar
      final controllerState = ref.read(profileControllerProvider);
      if (controllerState is ProfileUiError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controllerState.message),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) {
      return true;
    }

    // Show confirmation dialog if there are unsaved changes
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar cambios'),
        content: const Text(
          '¿Estás seguro de que quieres descartar los cambios?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileState = ref.watch(myProfileProvider);
    final controllerState = ref.watch(profileControllerProvider);

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop && _hasChanges) {
          final shouldPop = await _onWillPop();
          if (shouldPop && context.mounted) {
            context.pop();
          }
        }
      },
      child: AppScaffold(
        title: 'Editar perfil',
        body: profileState.when(
          data: (profile) {
            if (profile == null) {
              return const Center(
                child: Text('No se pudo cargar el perfil'),
              );
            }

            // Initialize fields with current profile data
            _initializeFields(profile.fullName, profile.bio);

            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Full Name Field
                  AppTextField(
                    controller: _fullNameController,
                    label: 'Nombre completo',
                    hint: 'Ej: Juan Pérez',
                    prefixIcon: Icons.person_outline,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 100,
                    validator: Validators.validateFullName,
                    enabled: controllerState is! ProfileUiLoading,
                  ),
                  const SizedBox(height: 16),

                  // Bio Field
                  AppTextField(
                    controller: _bioController,
                    label: 'Biografía',
                    hint: 'Cuéntanos sobre ti...',
                    prefixIcon: Icons.notes_outlined,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.newline,
                    maxLines: 5,
                    minLines: 3,
                    maxLength: 500,
                    validator: Validators.validateBio,
                    enabled: controllerState is! ProfileUiLoading,
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  PrimaryButton(
                    label: 'Guardar cambios',
                    onPressed:
                        controllerState is ProfileUiLoading ? null : _saveChanges,
                    isLoading: controllerState is ProfileUiLoading,
                  ),

                  // Error message
                  if (controllerState is ProfileUiError)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Card(
                        color: theme.colorScheme.errorContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: theme.colorScheme.onErrorContainer,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  controllerState.message,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Help text
                  Card(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 20,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Consejos',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '• Usa tu nombre real para que te encuentren tus conocidos\n'
                            '• Escribe una bio atractiva que describa tus intereses\n'
                            '• Sé auténtico y positivo',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error al cargar perfil',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => ref.invalidate(myProfileProvider),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
