import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Result of a media upload operation.
sealed class UploadResult {
  const UploadResult();
}

class UploadSuccess extends UploadResult {
  const UploadSuccess(this.downloadUrl);
  final String downloadUrl;
}

class UploadError extends UploadResult {
  const UploadError(this.message, [this.code]);
  final String message;
  final String? code;
}

class UploadProgress extends UploadResult {
  const UploadProgress(this.progress);

  /// Progress from 0.0 to 1.0
  final double progress;
}

/// Service for uploading media files to Firebase Storage.
class MediaUploadService {
  MediaUploadService({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  /// Upload a profile photo for a user.
  ///
  /// Path: users/{uid}/profile/photo.jpg
  /// Returns the download URL on success.
  Future<UploadResult> uploadProfilePhoto({
    required String uid,
    required String filePath,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return const UploadError('File not found');
      }

      // Create storage reference
      final ref = _storage.ref().child('users/$uid/profile/photo.jpg');

      // Upload with metadata
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'uploadedAt': DateTime.now().toIso8601String(),
          'uid': uid,
        },
      );

      final uploadTask = ref.putFile(file, metadata);

      // Track progress if callback provided
      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((event) {
          final progress = event.bytesTransferred / event.totalBytes;
          onProgress(progress);
        });
      }

      // Wait for completion
      await uploadTask;

      // Get download URL
      final downloadUrl = await ref.getDownloadURL();
      return UploadSuccess(downloadUrl);
    } on FirebaseException catch (e) {
      return UploadError(e.message ?? 'Upload failed', e.code);
    } catch (e) {
      return UploadError('Unexpected error: $e');
    }
  }

  /// Upload a generic file for a user.
  ///
  /// Path: users/{uid}/{folder}/{filename}
  Future<UploadResult> uploadUserFile({
    required String uid,
    required String folder,
    required String filename,
    required String filePath,
    String contentType = 'application/octet-stream',
    void Function(double progress)? onProgress,
  }) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return const UploadError('File not found');
      }

      final ref = _storage.ref().child('users/$uid/$folder/$filename');

      final metadata = SettableMetadata(
        contentType: contentType,
        customMetadata: {
          'uploadedAt': DateTime.now().toIso8601String(),
          'uid': uid,
        },
      );

      final uploadTask = ref.putFile(file, metadata);

      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((event) {
          final progress = event.bytesTransferred / event.totalBytes;
          onProgress(progress);
        });
      }

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();
      return UploadSuccess(downloadUrl);
    } on FirebaseException catch (e) {
      return UploadError(e.message ?? 'Upload failed', e.code);
    } catch (e) {
      return UploadError('Unexpected error: $e');
    }
  }

  /// Delete a file from storage.
  Future<bool> deleteFile(String path) async {
    try {
      await _storage.ref().child(path).delete();
      return true;
    } catch (e) {
      return false;
    }
  }
}

/// Provider for MediaUploadService.
final mediaUploadServiceProvider = Provider<MediaUploadService>((ref) {
  return MediaUploadService();
});
