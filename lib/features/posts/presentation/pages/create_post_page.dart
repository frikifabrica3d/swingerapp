import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../../shared/services/image_picker_service.dart';
import '../../../../shared/services/permissions_service.dart';
import '../providers/posts_providers.dart';

class CreatePostPage extends ConsumerStatefulWidget {
  const CreatePostPage({super.key});

  @override
  ConsumerState<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends ConsumerState<CreatePostPage> {
  final _contentController = TextEditingController();
  final List<File> _selectedMedia = [];
  final int _maxMediaCount = 5;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  bool get _canPost =>
      _contentController.text.trim().isNotEmpty || _selectedMedia.isNotEmpty;

  Future<void> _pickMedia() async {
    if (_selectedMedia.length >= _maxMediaCount) {
      _showError('Máximo $_maxMediaCount imágenes');
      return;
    }

    final source = await _showMediaSourcePicker();
    if (source == null) return;

    final permissionsService = ref.read(permissionsServiceProvider);
    final imagePicker = ref.read(imagePickerServiceProvider);

    // Check permissions
    if (source == MediaSource.camera) {
      final result = await permissionsService.requestCamera();
      if (!result.isGranted) {
        _showPermissionDenied(permissionsService, isCamera: true);
        return;
      }
    } else {
      final result = await permissionsService.requestPhotos();
      if (!result.isGranted) {
        _showPermissionDenied(permissionsService);
        return;
      }
    }

    // Pick image
    final String? imagePath = source == MediaSource.camera
        ? await imagePicker.pickFromCamera()
        : await imagePicker.pickFromGallery();

    if (imagePath == null) return;

    final file = File(imagePath);
    if (!await file.exists()) {
      _showError('El archivo no existe');
      return;
    }

    setState(() {
      _selectedMedia.add(file);
    });
  }

  Future<MediaSource?> _showMediaSourcePicker() async {
    return showModalBottomSheet<MediaSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galería'),
              onTap: () => Navigator.pop(context, MediaSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Cámara'),
              onTap: () => Navigator.pop(context, MediaSource.camera),
            ),
          ],
        ),
      ),
    );
  }

  void _showPermissionDenied(PermissionsService service, {bool isCamera = false}) {
    final type = isCamera ? 'cámara' : 'galería';
    service.showSettingsDialog(
      context: context,
      title: 'Permiso requerido',
      message: 'Necesitamos acceso a tu $type para añadir imágenes.',
    );
  }

  void _removeMedia(int index) {
    setState(() {
      _selectedMedia.removeAt(index);
    });
  }

  Future<void> _createPost() async {
    if (!_canPost) return;

    final content = _contentController.text.trim();

    if (_selectedMedia.isNotEmpty) {
      await ref.read(createPostControllerProvider.notifier).createPostWithMedia(
        content: content,
        mediaFiles: _selectedMedia,
      );
    } else {
      await ref.read(createPostControllerProvider.notifier).createPost(
        content: content,
      );
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Listen to controller state
    ref.listen(createPostControllerProvider, (prev, next) {
      next.when(
        data: (progress) {
          // If progress is 1.0 or null after loading, post was created
          if (prev is AsyncLoading && progress != null) {
            // Success - navigate back
            context.pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Publicación creada'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        error: (error, _) {
          _showError(error.toString());
        },
        loading: () {},
      );
    });

    final state = ref.watch(createPostControllerProvider);
    final isLoading = state.isLoading;
    final uploadProgress = state.valueOrNull;

    return AppScaffold(
      title: 'Crear Publicación',
      actions: [
        TextButton(
          onPressed: (isLoading || !_canPost) ? null : _createPost,
          child: Text(
            'Publicar',
            style: TextStyle(
              color: (isLoading || !_canPost)
                  ? theme.disabledColor
                  : theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
      body: Column(
        children: [
          // Content input
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text field
                  TextField(
                    controller: _contentController,
                    maxLines: null,
                    minLines: 3,
                    decoration: const InputDecoration(
                      hintText: '¿Qué estás pensando?',
                      border: InputBorder.none,
                    ),
                    enabled: !isLoading,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),

                  // Media preview
                  if (_selectedMedia.isNotEmpty) ...[
                    _buildMediaPreview(theme),
                    const SizedBox(height: 16),
                  ],

                  // Upload progress
                  if (isLoading && uploadProgress != null && uploadProgress > 0) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subiendo imágenes...',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: uploadProgress),
                        const SizedBox(height: 4),
                        Text(
                          '${(uploadProgress * 100).toInt()}%',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),

          // Bottom toolbar
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: theme.dividerColor),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.photo_library),
                  onPressed: isLoading ? null : _pickMedia,
                  tooltip: 'Añadir foto',
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _selectedMedia.isEmpty
                        ? 'Añade hasta $_maxMediaCount fotos'
                        : '${_selectedMedia.length}/$_maxMediaCount fotos',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaPreview(ThemeData theme) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _selectedMedia.length + (_selectedMedia.length < _maxMediaCount ? 1 : 0),
        itemBuilder: (context, index) {
          // Add button
          if (index == _selectedMedia.length) {
            return _buildAddMediaButton(theme);
          }

          // Media item
          final file = _selectedMedia[index];
          return _buildMediaItem(file, index, theme);
        },
      ),
    );
  }

  Widget _buildAddMediaButton(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: _pickMedia,
        child: Container(
          width: 120,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Column(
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
      ),
    );
  }

  Widget _buildMediaItem(File file, int index, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              file,
              width: 120,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => _removeMedia(index),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum MediaSource { camera, gallery }
