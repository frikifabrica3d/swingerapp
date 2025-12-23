import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/storage_paths.dart';
import '../../../../shared/services/image_picker_service.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../domain/repositories/profile_repository.dart';
import 'my_profile_provider.dart';

/// States for photo upload operations.
sealed class PhotoUploadState {
  const PhotoUploadState();
}

class PhotoUploadIdle extends PhotoUploadState {
  const PhotoUploadIdle();
}

class PhotoUploadPicking extends PhotoUploadState {
  const PhotoUploadPicking();
}

class PhotoUploadSelected extends PhotoUploadState {
  const PhotoUploadSelected(this.filePath);
  final String filePath;
}

class PhotoUploadUploading extends PhotoUploadState {
  const PhotoUploadUploading(this.progress, [this.filePath]);
  final double progress;
  final String? filePath;
}

class PhotoUploadSuccess extends PhotoUploadState {
  const PhotoUploadSuccess(this.downloadUrl);
  final String downloadUrl;
}

class PhotoUploadError extends PhotoUploadState {
  const PhotoUploadError(this.message, {this.filePath});
  final String message;
  final String? filePath;
}

/// Controller for photo upload in onboarding.
class PhotoUploadController extends StateNotifier<PhotoUploadState> {
  PhotoUploadController({
    required ProfileRepository repository,
    required ImagePickerService imagePicker,
    required Ref ref,
  }) : _repository = repository,
       _imagePicker = imagePicker,
       _ref = ref,
       super(const PhotoUploadIdle());

  final ProfileRepository _repository;
  final ImagePickerService _imagePicker;
  final Ref _ref;

  String? get _currentUid => _ref.read(authStateProvider).valueOrNull?.uid;

  /// Pick image from gallery.
  Future<void> pickFromGallery() async {
    state = const PhotoUploadPicking();

    final path = await _imagePicker.pickFromGallery();

    if (path == null) {
      state = const PhotoUploadIdle();
      return;
    }

    // Validate file
    final validationError = await _validateFile(path);
    if (validationError != null) {
      state = PhotoUploadError(validationError);
      return;
    }

    state = PhotoUploadSelected(path);
  }

  /// Pick image from camera.
  Future<void> pickFromCamera() async {
    state = const PhotoUploadPicking();

    final path = await _imagePicker.pickFromCamera();

    if (path == null) {
      state = const PhotoUploadIdle();
      return;
    }

    // Validate file
    final validationError = await _validateFile(path);
    if (validationError != null) {
      state = PhotoUploadError(validationError);
      return;
    }

    state = PhotoUploadSelected(path);
  }

  /// Upload the selected photo as avatar.
  Future<String?> uploadAvatar() async {
    final currentState = state;
    String? filePath;

    if (currentState is PhotoUploadSelected) {
      filePath = currentState.filePath;
    } else if (currentState is PhotoUploadError &&
        currentState.filePath != null) {
      filePath = currentState.filePath;
    }

    if (filePath == null) {
      state = const PhotoUploadError('No hay foto seleccionada');
      return null;
    }

    final uid = _currentUid;
    if (uid == null) {
      state = const PhotoUploadError('No estás autenticado');
      return null;
    }

    state = PhotoUploadUploading(0.0, filePath);

    final result = await _repository.uploadAvatar(
      uid: uid,
      filePath: filePath,
      onProgress: (progress) {
        if (mounted) {
          state = PhotoUploadUploading(progress, filePath);
        }
      },
    );

    switch (result) {
      case ProfileSuccess(:final data):
        state = PhotoUploadSuccess(data);
        return data;
      case ProfileError(:final message):
        state = PhotoUploadError(message, filePath: filePath);
        return null;
    }
  }

  /// Clear selection and reset to idle.
  void clearSelection() {
    state = const PhotoUploadIdle();
  }

  /// Retry after error.
  void retry() {
    final currentState = state;
    if (currentState is PhotoUploadError && currentState.filePath != null) {
      state = PhotoUploadSelected(currentState.filePath!);
    } else {
      state = const PhotoUploadIdle();
    }
  }

  /// Get the current selected file path (if any).
  String? get selectedFilePath {
    final currentState = state;
    if (currentState is PhotoUploadSelected) return currentState.filePath;
    if (currentState is PhotoUploadUploading) return currentState.filePath;
    if (currentState is PhotoUploadError) return currentState.filePath;
    return null;
  }

  /// Get the uploaded URL (if successful).
  String? get uploadedUrl {
    final currentState = state;
    if (currentState is PhotoUploadSuccess) return currentState.downloadUrl;
    return null;
  }

  /// Check if currently uploading.
  bool get isUploading => state is PhotoUploadUploading;

  /// Check if has error.
  bool get hasError => state is PhotoUploadError;

  /// Check if has selection.
  bool get hasSelection =>
      state is PhotoUploadSelected ||
      state is PhotoUploadSuccess ||
      (state is PhotoUploadError &&
          (state as PhotoUploadError).filePath != null);

  /// Validate file before upload.
  Future<String?> _validateFile(String path) async {
    try {
      final file = File(path);

      if (!await file.exists()) {
        return 'El archivo no existe';
      }

      final size = await file.length();
      if (!StoragePaths.isFileSizeValid(size)) {
        return StoragePaths.fileSizeError(size);
      }

      // Check content type by extension
      final contentType = StoragePaths.getContentTypeFromExtension(path);
      if (!contentType.startsWith('image/')) {
        return 'Solo se permiten imágenes';
      }

      return null;
    } catch (e) {
      return 'Error al validar el archivo';
    }
  }
}

/// Provider for photo upload controller.
final photoUploadControllerProvider =
    StateNotifierProvider<PhotoUploadController, PhotoUploadState>((ref) {
      final repository = ref.watch(profileRepositoryProvider);
      final imagePicker = ref.watch(imagePickerServiceProvider);

      return PhotoUploadController(
        repository: repository,
        imagePicker: imagePicker,
        ref: ref,
      );
    });
