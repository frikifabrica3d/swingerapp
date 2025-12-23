import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../models/profile_photo_model.dart';

/// Exception for photo datasource errors.
class PhotoDatasourceException implements Exception {
  const PhotoDatasourceException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Result type for photo operations.
sealed class PhotoResult<T> {
  const PhotoResult();
}

class PhotoSuccess<T> extends PhotoResult<T> {
  const PhotoSuccess(this.data);
  final T data;
}

class PhotoFailure<T> extends PhotoResult<T> {
  const PhotoFailure(this.message, {this.code});
  final String message;
  final String? code;
}

/// Datasource for profile photos Firestore operations.
/// Handles CRUD for: users/{uid}/photos/{photoId}
class ProfilePhotosFirestoreDatasource {
  ProfilePhotosFirestoreDatasource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Get photos collection reference for a user.
  CollectionReference<Map<String, dynamic>> _photosRef(String uid) {
    return _firestore.collection(FirestorePaths.userPhotos(uid));
  }

  /// Create a photo document.
  ///
  /// Creates: users/{uid}/photos/{photoId}
  /// Ensures atomicity - either creates successfully or fails completely.
  Future<PhotoResult<ProfilePhotoModel>> createPhoto({
    required String uid,
    required String photoId,
    required String storagePath,
    required String downloadUrl,
    int? order,
    bool isPrimary = false,
    int? width,
    int? height,
  }) async {
    try {
      final docRef = _photosRef(uid).doc(photoId);

      // Check if photo already exists (collision prevention)
      final existing = await docRef.get();
      if (existing.exists) {
        return const PhotoFailure(
          'Ya existe una foto con este ID',
          code: 'already-exists',
        );
      }

      // Determine order if not provided
      int effectiveOrder = order ?? 0;
      if (order == null) {
        // Get current photo count for auto-ordering
        final snapshot = await _photosRef(uid).count().get();
        effectiveOrder = snapshot.count ?? 0;
      }

      final model = ProfilePhotoModel(
        id: photoId,
        storagePath: storagePath,
        downloadUrl: downloadUrl,
        createdAt: DateTime.now(),
        order: effectiveOrder,
        isPrimary: isPrimary,
        width: width,
        height: height,
      );

      await docRef.set(model.toFirestore());

      return PhotoSuccess(model);
    } on FirebaseException catch (e) {
      return PhotoFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return PhotoFailure('Error al crear foto: $e');
    }
  }

  /// Get a single photo by ID.
  Future<PhotoResult<ProfilePhotoModel?>> getPhoto({
    required String uid,
    required String photoId,
  }) async {
    try {
      final doc = await _photosRef(uid).doc(photoId).get();
      if (!doc.exists) {
        return const PhotoSuccess(null);
      }
      return PhotoSuccess(ProfilePhotoModel.fromFirestore(doc));
    } on FirebaseException catch (e) {
      return PhotoFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return PhotoFailure('Error al obtener foto: $e');
    }
  }

  /// List all photos for a user (ordered by order field).
  Future<PhotoResult<List<ProfilePhotoModel>>> listPhotos({
    required String uid,
    int? limit,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _photosRef(
        uid,
      ).orderBy('order', descending: false);

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      final photos = snapshot.docs
          .map((doc) => ProfilePhotoModel.fromFirestore(doc))
          .toList();

      return PhotoSuccess(photos);
    } on FirebaseException catch (e) {
      return PhotoFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return PhotoFailure('Error al listar fotos: $e');
    }
  }

  /// Watch photos for a user (real-time updates).
  Stream<List<ProfilePhotoModel>> watchPhotos({
    required String uid,
    int? limit,
  }) {
    Query<Map<String, dynamic>> query = _photosRef(
      uid,
    ).orderBy('order', descending: false);

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => ProfilePhotoModel.fromFirestore(doc))
          .toList(),
    );
  }

  /// Delete a photo document.
  Future<PhotoResult<void>> deletePhoto({
    required String uid,
    required String photoId,
  }) async {
    try {
      await _photosRef(uid).doc(photoId).delete();
      return const PhotoSuccess(null);
    } on FirebaseException catch (e) {
      return PhotoFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return PhotoFailure('Error al eliminar foto: $e');
    }
  }

  /// Update photo fields (order, isPrimary, etc).
  Future<PhotoResult<void>> updatePhoto({
    required String uid,
    required String photoId,
    int? order,
    bool? isPrimary,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (order != null) updates['order'] = order;
      if (isPrimary != null) updates['isPrimary'] = isPrimary;

      if (updates.isEmpty) {
        return const PhotoSuccess(null);
      }

      await _photosRef(uid).doc(photoId).update(updates);
      return const PhotoSuccess(null);
    } on FirebaseException catch (e) {
      return PhotoFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return PhotoFailure('Error al actualizar foto: $e');
    }
  }

  /// Reorder photos (batch update).
  ///
  /// [orderedIds] - List of photo IDs in desired order.
  Future<PhotoResult<void>> reorderPhotos({
    required String uid,
    required List<String> orderedIds,
  }) async {
    try {
      final batch = _firestore.batch();

      for (int i = 0; i < orderedIds.length; i++) {
        final docRef = _photosRef(uid).doc(orderedIds[i]);
        batch.update(docRef, {'order': i});
      }

      await batch.commit();
      return const PhotoSuccess(null);
    } on FirebaseException catch (e) {
      return PhotoFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return PhotoFailure('Error al reordenar fotos: $e');
    }
  }

  /// Set a photo as primary (and unset others).
  Future<PhotoResult<void>> setPrimaryPhoto({
    required String uid,
    required String photoId,
  }) async {
    try {
      // Use transaction for consistency
      await _firestore.runTransaction((transaction) async {
        // Get all photos
        final photosSnapshot = await _photosRef(uid).get();

        for (final doc in photosSnapshot.docs) {
          final isPrimary = doc.id == photoId;
          transaction.update(doc.reference, {'isPrimary': isPrimary});
        }
      });

      return const PhotoSuccess(null);
    } on FirebaseException catch (e) {
      return PhotoFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return PhotoFailure('Error al establecer foto principal: $e');
    }
  }

  /// Get photo count for a user.
  Future<PhotoResult<int>> getPhotoCount({required String uid}) async {
    try {
      final snapshot = await _photosRef(uid).count().get();
      return PhotoSuccess(snapshot.count ?? 0);
    } on FirebaseException catch (e) {
      return PhotoFailure(_mapFirebaseError(e), code: e.code);
    } catch (e) {
      return PhotoFailure('Error al contar fotos: $e');
    }
  }

  /// Map Firebase errors to user-friendly messages.
  String _mapFirebaseError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'No tienes permiso para realizar esta acción';
      case 'not-found':
        return 'La foto no existe';
      case 'already-exists':
        return 'La foto ya existe';
      case 'unavailable':
        return 'Servicio no disponible. Intenta de nuevo';
      default:
        return e.message ?? 'Error: ${e.code}';
    }
  }
}
