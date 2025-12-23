import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import '../../../../core/constants/storage_paths.dart';

/// Exception for storage validation errors.
class PostStorageException implements Exception {
  const PostStorageException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Result of a post media upload.
class PostMediaUploadResult {
  const PostMediaUploadResult({
    required this.mediaId,
    required this.downloadUrl,
    required this.storagePath,
  });

  final String mediaId;
  final String downloadUrl;
  final String storagePath;
}

/// Upload progress callback type.
typedef UploadProgressCallback = void Function(int current, int total, double progress);

/// Datasource for post-related Storage operations.
/// Handles post media upload/delete.
abstract class PostsStorageDataSource {
  /// Upload single media file for a post.
  Future<PostMediaUploadResult> uploadPostMedia({
    required String postId,
    required File file,
    void Function(double progress)? onProgress,
  });

  /// Upload multiple media files for a post.
  /// Returns list of upload results in the same order as input files.
  Future<List<PostMediaUploadResult>> uploadPostMediaBatch({
    required String postId,
    required List<File> files,
    UploadProgressCallback? onProgress,
  });

  /// Delete a single media file.
  Future<void> deletePostMedia(String storagePath);

  /// Delete all media files for a post.
  Future<void> deletePostMediaBatch(List<String> storagePaths);
}

class PostsStorageDataSourceImpl implements PostsStorageDataSource {
  PostsStorageDataSourceImpl({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  @override
  Future<PostMediaUploadResult> uploadPostMedia({
    required String postId,
    required File file,
    void Function(double progress)? onProgress,
  }) async {
    // Validate file exists
    if (!await file.exists()) {
      throw const PostStorageException('El archivo no existe');
    }

    // Validate file size
    final fileSize = await file.length();
    if (!StoragePaths.isFileSizeValid(fileSize)) {
      throw PostStorageException(
        StoragePaths.fileSizeError(fileSize),
        code: 'file-too-large',
      );
    }

    // Determine content type
    final contentType = StoragePaths.getContentTypeFromExtension(file.path);

    try {
      final mediaId = StoragePaths.generateMediaId();
      final path = StoragePaths.postMediaPath(postId, mediaId);
      final ref = _storage.ref().child(path);

      final metadata = SettableMetadata(
        contentType: contentType,
        customMetadata: {
          'uploadedAt': DateTime.now().toIso8601String(),
          'postId': postId,
          'mediaId': mediaId,
          'type': 'post-media',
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

      return PostMediaUploadResult(
        mediaId: mediaId,
        downloadUrl: downloadUrl,
        storagePath: path,
      );
    } on FirebaseException catch (e) {
      throw PostStorageException(
        'Error al subir archivo: ${e.message ?? e.code}',
        code: e.code,
      );
    } catch (e) {
      throw PostStorageException('Error inesperado al subir archivo: $e');
    }
  }

  @override
  Future<List<PostMediaUploadResult>> uploadPostMediaBatch({
    required String postId,
    required List<File> files,
    UploadProgressCallback? onProgress,
  }) async {
    if (files.isEmpty) {
      return [];
    }

    final results = <PostMediaUploadResult>[];
    final totalFiles = files.length;

    for (int i = 0; i < files.length; i++) {
      final file = files[i];

      try {
        final result = await uploadPostMedia(
          postId: postId,
          file: file,
          onProgress: onProgress != null
              ? (progress) => onProgress(i, totalFiles, progress)
              : null,
        );
        results.add(result);
      } catch (e) {
        // If one file fails, we can decide to:
        // 1. Stop and throw (current behavior)
        // 2. Continue and collect errors (more resilient)
        // For now, we'll stop on first error
        rethrow;
      }
    }

    return results;
  }

  @override
  Future<void> deletePostMedia(String storagePath) async {
    try {
      final ref = _storage.ref().child(storagePath);
      await ref.delete();
    } on FirebaseException catch (e) {
      // If file doesn't exist, it's already "deleted" (idempotent)
      if (e.code == 'object-not-found') {
        return;
      }
      throw PostStorageException(
        'Error al eliminar archivo: ${e.message ?? e.code}',
        code: e.code,
      );
    } catch (e) {
      throw PostStorageException('Error inesperado al eliminar archivo: $e');
    }
  }

  @override
  Future<void> deletePostMediaBatch(List<String> storagePaths) async {
    if (storagePaths.isEmpty) {
      return;
    }

    // Delete all files concurrently for better performance
    final deleteFutures = storagePaths.map(
      (path) => deletePostMedia(path),
    );

    await Future.wait(deleteFutures, eagerError: false);
  }
}
