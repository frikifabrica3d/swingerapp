import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import '../../../../core/constants/storage_paths.dart';

/// Exception for storage validation errors.
class StorageValidationException implements Exception {
  const StorageValidationException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Result of a storage operation.
sealed class StorageResult<T> {
  const StorageResult();
}

class StorageSuccess<T> extends StorageResult<T> {
  const StorageSuccess(this.data);
  final T data;
}

class StorageFailure<T> extends StorageResult<T> {
  const StorageFailure(this.message, {this.code});
  final String message;
  final String? code;
}

/// Upload progress callback type.
typedef UploadProgressCallback = void Function(double progress);

/// Datasource for profile-related Storage operations.
/// Handles avatar and profile photos upload/delete.
class ProfileStorageDatasource {
  ProfileStorageDatasource({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  // ============ Avatar Operations ============

  /// Upload avatar image.
  ///
  /// Returns download URL on success.
  /// Validates file size and type before upload.
  Future<StorageResult<String>> uploadAvatar({
    required String uid,
    required File file,
    UploadProgressCallback? onProgress,
  }) async {
    // Validate file exists
    if (!await file.exists()) {
      return const StorageFailure('El archivo no existe');
    }

    // Validate file size
    final fileSize = await file.length();
    if (!StoragePaths.isFileSizeValid(fileSize)) {
      return StorageFailure(
        StoragePaths.fileSizeError(fileSize),
        code: 'file-too-large',
      );
    }

    // Determine content type
    final contentType = StoragePaths.getContentTypeFromExtension(file.path);

    try {
      final path = StoragePaths.avatarPath(uid);
      final ref = _storage.ref().child(path);

      final metadata = SettableMetadata(
        contentType: contentType,
        customMetadata: {
          'uploadedAt': DateTime.now().toIso8601String(),
          'uid': uid,
          'type': 'avatar',
        },
      );

      final uploadTask = ref.putFile(file, metadata);

      // Track progress
      if (onProgress != null) {
        uploadTask.snapshotEvents.listen(
          (event) {
            if (event.totalBytes > 0) {
              onProgress(event.bytesTransferred / event.totalBytes);
            }
          },
          onError: (_) {}, // Ignore stream errors
        );
      }

      // Wait for completion
      await uploadTask;

      // Get download URL
      final downloadUrl = await ref.getDownloadURL();
      return StorageSuccess(downloadUrl);
    } on FirebaseException catch (e) {
      return StorageFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return StorageFailure('Error inesperado: $e');
    }
  }

  /// Delete avatar image.
  Future<StorageResult<void>> deleteAvatar({required String uid}) async {
    try {
      final path = StoragePaths.avatarPath(uid);
      final ref = _storage.ref().child(path);
      await ref.delete();
      return const StorageSuccess(null);
    } on FirebaseException catch (e) {
      // If file doesn't exist, consider it a success
      if (e.code == 'object-not-found') {
        return const StorageSuccess(null);
      }
      return StorageFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return StorageFailure('Error inesperado: $e');
    }
  }

  /// Get avatar download URL.
  Future<StorageResult<String?>> getAvatarUrl({required String uid}) async {
    try {
      final path = StoragePaths.avatarPath(uid);
      final ref = _storage.ref().child(path);
      final url = await ref.getDownloadURL();
      return StorageSuccess(url);
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        return const StorageSuccess(null);
      }
      return StorageFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return StorageFailure('Error inesperado: $e');
    }
  }

  // ============ Profile Photos Operations ============

  /// Upload a profile photo (for grid).
  ///
  /// [photoId] - Unique ID for the photo (use StoragePaths.generatePhotoId())
  /// Returns download URL on success.
  Future<StorageResult<String>> uploadProfilePhoto({
    required String uid,
    required String photoId,
    required File file,
    UploadProgressCallback? onProgress,
  }) async {
    // Validate file exists
    if (!await file.exists()) {
      return const StorageFailure('El archivo no existe');
    }

    // Validate file size
    final fileSize = await file.length();
    if (!StoragePaths.isFileSizeValid(fileSize)) {
      return StorageFailure(
        StoragePaths.fileSizeError(fileSize),
        code: 'file-too-large',
      );
    }

    // Determine content type
    final contentType = StoragePaths.getContentTypeFromExtension(file.path);

    try {
      final path = StoragePaths.photoPath(uid, photoId);
      final ref = _storage.ref().child(path);

      final metadata = SettableMetadata(
        contentType: contentType,
        customMetadata: {
          'uploadedAt': DateTime.now().toIso8601String(),
          'uid': uid,
          'photoId': photoId,
          'type': 'profile_photo',
        },
      );

      final uploadTask = ref.putFile(file, metadata);

      // Track progress
      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((event) {
          if (event.totalBytes > 0) {
            onProgress(event.bytesTransferred / event.totalBytes);
          }
        }, onError: (_) {});
      }

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();
      return StorageSuccess(downloadUrl);
    } on FirebaseException catch (e) {
      return StorageFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return StorageFailure('Error inesperado: $e');
    }
  }

  /// Delete a profile photo.
  Future<StorageResult<void>> deleteProfilePhoto({
    required String uid,
    required String photoId,
  }) async {
    try {
      final path = StoragePaths.photoPath(uid, photoId);
      final ref = _storage.ref().child(path);
      await ref.delete();
      return const StorageSuccess(null);
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        return const StorageSuccess(null);
      }
      return StorageFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return StorageFailure('Error inesperado: $e');
    }
  }

  /// List all profile photos for a user.
  Future<StorageResult<List<String>>> listProfilePhotos({
    required String uid,
  }) async {
    try {
      final folderPath = StoragePaths.photosFolder(uid);
      final ref = _storage.ref().child(folderPath);
      final result = await ref.listAll();

      final urls = <String>[];
      for (final item in result.items) {
        try {
          final url = await item.getDownloadURL();
          urls.add(url);
        } catch (_) {
          // Skip items that fail to get URL
        }
      }

      return StorageSuccess(urls);
    } on FirebaseException catch (e) {
      return StorageFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return StorageFailure('Error inesperado: $e');
    }
  }

  // ============ Helpers ============

  /// Map Firebase errors to user-friendly messages.
  String _mapFirebaseError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
      case 'unauthorized':
        return 'No tienes permiso para realizar esta acción';
      case 'object-not-found':
        return 'El archivo no existe';
      case 'canceled':
        return 'Subida cancelada';
      case 'retry-limit-exceeded':
        return 'Error de conexión. Intenta de nuevo';
      case 'invalid-checksum':
        return 'Error al verificar el archivo. Intenta de nuevo';
      case 'quota-exceeded':
        return 'Límite de almacenamiento alcanzado';
      default:
        return e.message ?? 'Error de almacenamiento: ${e.code}';
    }
  }
}
