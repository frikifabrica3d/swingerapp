import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/services/image_picker_service.dart';
import '../../../../shared/services/permissions_service.dart';
import '../../domain/entities/profile_photo.dart';
import '../providers/photo_grid_provider.dart';

/// Grid widget for displaying and managing profile photos.
/// Allows upload, delete, and set primary operations.
class ProfilePhotoGrid extends ConsumerStatefulWidget {
  const ProfilePhotoGrid({
    super.key,
    this.crossAxisCount = 3,
    this.maxPhotos = 6,
    this.spacing = 4,
    this.showAddButton = true,
    this.onPhotoTapped,
  });

  /// Number of columns in the grid.
  final int crossAxisCount;

  /// Maximum number of photos allowed.
  final int maxPhotos;

  /// Spacing between grid items.
  final double spacing;

  /// Whether to show the add button.
  final bool showAddButton;

  /// Callback when a photo is tapped.
  final void Function(ProfilePhoto photo)? onPhotoTapped;

  @override
  ConsumerState<ProfilePhotoGrid> createState() => _ProfilePhotoGridState();
}

class _ProfilePhotoGridState extends ConsumerState<ProfilePhotoGrid> {
  bool _isPickingImage = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gridState = ref.watch(photoGridControllerProvider);

    return switch (gridState) {
      PhotoGridInitial() => const Center(child: CircularProgressIndicator()),
      PhotoGridLoading() => const Center(child: CircularProgressIndicator()),
      PhotoGridError(:final message) => _buildError(theme, message),
      PhotoGridLoaded(:final photos) => _buildGrid(theme, photos, null),
      PhotoGridUploading(:final photos, :final uploadProgress) => _buildGrid(
        theme,
        photos,
        uploadProgress,
      ),
    };
  }

  Widget _buildError(ThemeData theme, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          TextButton(onPressed: _refresh, child: const Text('Reintentar')),
        ],
      ),
    );
  }

  Widget _buildGrid(
    ThemeData theme,
    List<ProfilePhoto> photos,
    double? uploadProgress,
  ) {
    // Calculate items: photos + add button (if allowed and not at max)
    final showAdd = widget.showAddButton && photos.length < widget.maxPhotos;
    final itemCount = photos.length + (showAdd ? 1 : 0);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        crossAxisSpacing: widget.spacing,
        mainAxisSpacing: widget.spacing,
        childAspectRatio: 1,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        // Add button is last item
        if (showAdd && index == photos.length) {
          return _buildAddButton(theme, uploadProgress);
        }

        return _buildPhotoItem(theme, photos[index]);
      },
    );
  }

  Widget _buildPhotoItem(ThemeData theme, ProfilePhoto photo) {
    return GestureDetector(
      onTap: () => widget.onPhotoTapped?.call(photo),
      onLongPress: () => _showPhotoOptions(photo),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Photo
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              photo.downloadUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.broken_image,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                );
              },
            ),
          ),

          // Primary badge
          if (photo.isPrimary)
            Positioned(
              top: 4,
              left: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Principal',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          // Delete button
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => _confirmDelete(photo),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(ThemeData theme, double? uploadProgress) {
    final isUploading = uploadProgress != null;

    return GestureDetector(
      onTap: isUploading || _isPickingImage ? null : _pickAndUploadPhoto,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.3),
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: isUploading
            ? _buildUploadingIndicator(theme, uploadProgress)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 32,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Añadir',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildUploadingIndicator(ThemeData theme, double progress) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(value: progress, strokeWidth: 3),
        ),
        const SizedBox(height: 4),
        Text('${(progress * 100).toInt()}%', style: theme.textTheme.labelSmall),
      ],
    );
  }

  Future<void> _pickAndUploadPhoto() async {
    if (_isPickingImage) return;

    setState(() => _isPickingImage = true);

    try {
      // Check permissions first
      final permissionsService = ref.read(permissionsServiceProvider);
      final photosPermission = await permissionsService.checkPhotos();

      if (photosPermission == AppPermissionStatus.denied) {
        final result = await permissionsService.requestPhotos();
        if (!result.isGranted) {
          if (mounted) {
            _showPermissionDeniedDialog(permissionsService);
          }
          return;
        }
      } else if (photosPermission == AppPermissionStatus.permanentlyDenied) {
        if (mounted) {
          _showPermissionDeniedDialog(permissionsService);
        }
        return;
      }

      // Show source picker
      final source = await _showSourcePicker();
      if (source == null) return;

      // Pick image
      final imagePicker = ref.read(imagePickerServiceProvider);
      String? filePath;

      if (source == ImageSource.camera) {
        // Check camera permission
        final cameraPermission = await permissionsService.checkCamera();
        if (cameraPermission != AppPermissionStatus.granted) {
          final result = await permissionsService.requestCamera();
          if (!result.isGranted) {
            if (mounted) {
              _showPermissionDeniedDialog(permissionsService, isCamera: true);
            }
            return;
          }
        }
        filePath = await imagePicker.pickFromCamera();
      } else {
        filePath = await imagePicker.pickFromGallery();
      }

      if (filePath == null) return; // User cancelled

      // Validate file exists
      final file = File(filePath);
      if (!await file.exists()) {
        _showError('El archivo no existe');
        return;
      }

      // Upload
      await ref
          .read(photoGridControllerProvider.notifier)
          .uploadPhoto(filePath);
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  Future<ImageSource?> _showSourcePicker() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galería'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Cámara'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
  }

  void _showPermissionDeniedDialog(
    PermissionsService service, {
    bool isCamera = false,
  }) {
    final type = isCamera ? 'cámara' : 'galería de fotos';
    service.showSettingsDialog(
      context: context,
      title: 'Permiso requerido',
      message:
          'Necesitamos acceso a tu $type para subir fotos. '
          'Por favor, habilita el permiso en ajustes.',
    );
  }

  void _showPhotoOptions(ProfilePhoto photo) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!photo.isPrimary)
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: const Text('Establecer como principal'),
                onTap: () {
                  Navigator.pop(context);
                  _setPrimary(photo);
                },
              ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: Colors.red.shade700),
              title: Text(
                'Eliminar',
                style: TextStyle(color: Colors.red.shade700),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(photo);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(ProfilePhoto photo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar foto'),
        content: const Text('¿Estás seguro de que quieres eliminar esta foto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _deletePhoto(photo);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Future<void> _deletePhoto(ProfilePhoto photo) async {
    await ref.read(photoGridControllerProvider.notifier).deletePhoto(photo.id);
  }

  Future<void> _setPrimary(ProfilePhoto photo) async {
    await ref.read(photoGridControllerProvider.notifier).setPrimary(photo.id);
  }

  void _refresh() {
    ref.read(photoGridControllerProvider.notifier).refresh();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
    );
  }
}

/// Image source for picker.
enum ImageSource { camera, gallery }
