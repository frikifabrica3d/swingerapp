import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/onboarding_steps.dart';
import '../../../profile/presentation/providers/photo_upload_controller.dart';
import '../providers/onboarding_controller.dart';
import '../widgets/onboarding_stepper.dart';

/// Photo upload page in onboarding.
class OnboardingPhotoPage extends ConsumerWidget {
  const OnboardingPhotoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final onboardingState = ref.watch(onboardingControllerProvider);
    final photoState = ref.watch(photoUploadControllerProvider);
    final photoController = ref.read(photoUploadControllerProvider.notifier);
    final onboardingController = ref.read(
      onboardingControllerProvider.notifier,
    );

    final isLoading =
        onboardingState is OnboardingUiLoading ||
        photoState is PhotoUploadUploading ||
        photoState is PhotoUploadPicking;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () => context.go(OnboardingRoutes.start),
        ),
        title: const Text('Tu foto de perfil'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const OnboardingStepper(currentStep: OnboardingStep.photo),
              const SizedBox(height: 32),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Photo preview/selector
                    _PhotoSelector(
                      state: photoState,
                      onTap: isLoading
                          ? null
                          : () => _showPhotoOptions(context, photoController),
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'Elige una foto que te represente',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Las fotos claras donde se vea tu rostro consiguen más conexiones.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),

                    // Error message from photo upload
                    if (photoState is PhotoUploadError) ...[
                      const SizedBox(height: 16),
                      _ErrorBanner(
                        message: photoState.message,
                        onRetry: photoController.hasSelection
                            ? () => photoController.retry()
                            : null,
                      ),
                    ],

                    // Error message from onboarding
                    if (onboardingState is OnboardingUiError) ...[
                      const SizedBox(height: 16),
                      _ErrorBanner(message: onboardingState.message),
                    ],
                  ],
                ),
              ),

              // Action buttons
              _ActionButtons(
                isLoading: isLoading,
                hasPhoto:
                    photoController.hasSelection ||
                    photoController.uploadedUrl != null,
                onSkip: () async {
                  final success = await onboardingController.skipStep(
                    OnboardingStep.photo,
                  );
                  if (success && context.mounted) {
                    context.go(OnboardingRoutes.details);
                  }
                },
                onContinue: () async {
                  String? photoUrl = photoController.uploadedUrl;

                  // Upload if we have a selection but not uploaded yet
                  if (photoUrl == null && photoController.hasSelection) {
                    photoUrl = await photoController.uploadAvatar();
                    if (photoUrl == null) return; // Upload failed
                  }

                  // Save to onboarding and continue
                  if (!context.mounted) return;
                  final success = await onboardingController.savePhoto(
                    photoUrl,
                  );
                  if (success && context.mounted) {
                    context.go(OnboardingRoutes.details);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPhotoOptions(
    BuildContext context,
    PhotoUploadController controller,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Seleccionar foto',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Tomar foto'),
                onTap: () {
                  Navigator.pop(context);
                  controller.pickFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Elegir de galería'),
                onTap: () {
                  Navigator.pop(context);
                  controller.pickFromGallery();
                },
              ),
              if (controller.hasSelection) ...[
                ListTile(
                  leading: Icon(
                    Icons.delete,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    'Eliminar foto',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    controller.clearSelection();
                  },
                ),
              ],
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Photo selector widget with preview.
class _PhotoSelector extends StatelessWidget {
  const _PhotoSelector({required this.state, required this.onTap});

  final PhotoUploadState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: _hasImage ? null : colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
              border: Border.all(color: colorScheme.primary, width: 3),
              image: _imageDecoration,
            ),
            child: _hasImage
                ? null
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo,
                        size: 48,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Añadir foto',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
          ),
          // Upload progress overlay
          if (state is PhotoUploadUploading) ...[
            Container(
              width: 200,
              height: 200,
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    value: (state as PhotoUploadUploading).progress,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${((state as PhotoUploadUploading).progress * 100).toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
          // Picking indicator
          if (state is PhotoUploadPicking) ...[
            Container(
              width: 200,
              height: 200,
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Seleccionando...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool get _hasImage {
    return state is PhotoUploadSelected ||
        state is PhotoUploadUploading ||
        state is PhotoUploadSuccess ||
        (state is PhotoUploadError &&
            (state as PhotoUploadError).filePath != null);
  }

  DecorationImage? get _imageDecoration {
    String? filePath;
    String? url;

    if (state is PhotoUploadSelected) {
      filePath = (state as PhotoUploadSelected).filePath;
    } else if (state is PhotoUploadUploading) {
      filePath = (state as PhotoUploadUploading).filePath;
    } else if (state is PhotoUploadSuccess) {
      url = (state as PhotoUploadSuccess).downloadUrl;
    } else if (state is PhotoUploadError) {
      filePath = (state as PhotoUploadError).filePath;
    }

    if (url != null) {
      return DecorationImage(image: NetworkImage(url), fit: BoxFit.cover);
    }
    if (filePath != null) {
      return DecorationImage(
        image: FileImage(File(filePath)),
        fit: BoxFit.cover,
      );
    }
    return null;
  }
}

/// Error banner widget.
class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colorScheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colorScheme.onErrorContainer),
            ),
          ),
          if (onRetry != null) ...[
            TextButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ],
      ),
    );
  }
}

/// Action buttons widget.
class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.isLoading,
    required this.hasPhoto,
    required this.onSkip,
    required this.onContinue,
  });

  final bool isLoading;
  final bool hasPhoto;
  final VoidCallback onSkip;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: isLoading ? null : onSkip,
            child: const Text('Omitir'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: FilledButton(
            onPressed: isLoading ? null : onContinue,
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(hasPhoto ? 'Continuar' : 'Continuar sin foto'),
          ),
        ),
      ],
    );
  }
}
