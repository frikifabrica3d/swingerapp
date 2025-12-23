import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../shared/services/image_picker_service.dart';
import '../../../../shared/services/permissions_service.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../domain/repositories/profile_repository.dart';
import '../providers/my_profile_provider.dart';
import '../widgets/profile_photo_grid.dart';

/// My Profile page - Shows current user's profile.
/// Uses data from myProfileProvider.
class MyProfilePage extends ConsumerWidget {
  const MyProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileState = ref.watch(myProfileProvider);

    return AppScaffold(
      title: 'Perfil',
      showBackButton: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () {
            context.push('/settings');
          },
          tooltip: 'Configuración',
        ),
      ],
      body: profileState.when(
        data: (profile) {
          if (profile == null) {
            return _buildNoProfile(context, ref, theme);
          }
          return _buildProfile(context, ref, theme, profile);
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
    );
  }

  Widget _buildNoProfile(BuildContext context, WidgetRef ref, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_off_outlined,
            size: 80,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text('No hay perfil cargado', style: theme.textTheme.titleLarge),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfile(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    dynamic profile,
  ) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),
          // Avatar
          Stack(
            children: [
              CircleAvatar(
                radius: AppConstants.avatarSizeLarge,
                backgroundColor: theme.colorScheme.primaryContainer,
                backgroundImage: profile.photoUrl != null
                    ? NetworkImage(profile.photoUrl!)
                    : null,
                child: profile.photoUrl == null
                    ? Icon(
                        Icons.person,
                        size: 60,
                        color: theme.colorScheme.onPrimaryContainer,
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: theme.colorScheme.primary,
                  child: IconButton(
                    icon: Icon(
                      Icons.camera_alt,
                      size: 18,
                      color: theme.colorScheme.onPrimary,
                    ),
                    onPressed: () => _uploadAvatar(context, ref),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Name
          Text(
            profile.fullName.isNotEmpty ? profile.fullName : 'Sin nombre',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          // Username
          if (profile.username.isNotEmpty)
            Text(
              '@${profile.username}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          const SizedBox(height: 8),
          // Bio
          if (profile.bio != null && profile.bio!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                profile.bio!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 24),
          // Stats row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStat(theme, '0', 'Posts'),
                _buildStat(theme, '0', 'Seguidores'),
                _buildStat(theme, '0', 'Siguiendo'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Edit profile button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  context.push('/edit-profile');
                },
                icon: const Icon(Icons.edit),
                label: const Text('Editar perfil'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          // Photos grid (real widget)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mis fotos',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const ProfilePhotoGrid(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(ThemeData theme, String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// Upload avatar image.
  /// Implementación ultra-segura para evitar errores con BuildContext desactivado.
  Future<void> _uploadAvatar(BuildContext context, WidgetRef ref) async {
    final pickerService = ref.read(imagePickerServiceProvider);
    final permissionsService = ref.read(permissionsServiceProvider);
    final currentUser = ref.read(currentUserProvider);

    if (currentUser == null) return;

    // 1. Mostrar selector de origen (Cámara / Galería)
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Seleccionar origen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Cámara'),
              onTap: () => Navigator.of(dialogContext).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galería'),
              onTap: () => Navigator.of(dialogContext).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null || !context.mounted) return;

    // 2. Comprobar permisos
    final permResult = source == ImageSource.camera
        ? await permissionsService.requestCamera()
        : await permissionsService.requestPhotos();

    if (!context.mounted) return;

    if (!permResult.isGranted) {
      if (permResult.needsSettings) {
        await permissionsService.showSettingsDialog(
          context: context,
          title: 'Permiso necesario',
          message:
              'Activa el acceso a la ${source == ImageSource.camera ? "cámara" : "galería"} en los ajustes.',
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Permiso denegado')));
      }
      return;
    }

    // 3. Tomar/Elegir foto
    final String? imagePath = source == ImageSource.camera
        ? await pickerService.pickFromCamera()
        : await pickerService.pickFromGallery();

    if (imagePath == null || !context.mounted) return;

    // 4. Mostrar cargando con PopScope para bloquear cierre accidental
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (loadingContext) => const PopScope(
        canPop: false,
        child: AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Subiendo avatar...'),
            ],
          ),
        ),
      ),
    );

    try {
      final repository = ref.read(profileRepositoryProvider);
      final profileResult = await repository.uploadAvatar(
        uid: currentUser.uid,
        filePath: imagePath,
      );

      // Verificamos si la página sigue montada antes de tocar UI
      if (!context.mounted) return;

      // Cerramos el diálogo (rootNavigator: true asegura encontrar el diálogo)
      Navigator.of(context, rootNavigator: true).pop();

      switch (profileResult) {
        case ProfileSuccess():
          ref.invalidate(myProfileProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Avatar actualizado correctamente')),
          );
        case ProfileError(:final message):
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $message')));
      }
    } catch (e) {
      if (context.mounted) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context, rootNavigator: true).pop();
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error inesperado: $e')));
      }
    }
  }
}

/// Image source for picker.
enum ImageSource { camera, gallery }
