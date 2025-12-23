import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/profile_photo.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';

/// Provider for profile repository.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl();
});

/// State for the photo grid.
sealed class PhotoGridState {
  const PhotoGridState();
}

class PhotoGridInitial extends PhotoGridState {
  const PhotoGridInitial();
}

class PhotoGridLoading extends PhotoGridState {
  const PhotoGridLoading();
}

class PhotoGridLoaded extends PhotoGridState {
  const PhotoGridLoaded(this.photos);
  final List<ProfilePhoto> photos;
}

class PhotoGridError extends PhotoGridState {
  const PhotoGridError(this.message);
  final String message;
}

class PhotoGridUploading extends PhotoGridState {
  const PhotoGridUploading(this.photos, this.uploadProgress);
  final List<ProfilePhoto> photos;
  final double uploadProgress;
}

/// Controller for managing profile photos grid.
class PhotoGridController extends StateNotifier<PhotoGridState> {
  PhotoGridController({required this.repository, required this.uid})
    : super(const PhotoGridInitial()) {
    loadPhotos();
  }

  final ProfileRepository repository;
  final String uid;

  /// Maximum number of photos allowed.
  static const int maxPhotos = 6;

  /// Load photos from repository.
  Future<void> loadPhotos() async {
    state = const PhotoGridLoading();

    final result = await repository.listGridPhotos(uid: uid);

    switch (result) {
      case ProfileSuccess(:final data):
        state = PhotoGridLoaded(data);
      case ProfileError(:final message):
        state = PhotoGridError(message);
    }
  }

  /// Upload a new photo.
  Future<bool> uploadPhoto(String filePath) async {
    // Get current photos
    final currentPhotos = switch (state) {
      PhotoGridLoaded(:final photos) => photos,
      PhotoGridUploading(:final photos) => photos,
      _ => <ProfilePhoto>[],
    };

    // Check max photos limit
    if (currentPhotos.length >= maxPhotos) {
      state = PhotoGridError('Máximo $maxPhotos fotos permitidas');
      await Future.delayed(const Duration(seconds: 2));
      state = PhotoGridLoaded(currentPhotos);
      return false;
    }

    // Set uploading state
    state = PhotoGridUploading(currentPhotos, 0.0);

    final result = await repository.uploadGridPhoto(
      uid: uid,
      filePath: filePath,
      onProgress: (progress) {
        state = PhotoGridUploading(currentPhotos, progress);
      },
    );

    switch (result) {
      case ProfileSuccess(:final data):
        final updatedPhotos = [...currentPhotos, data];
        state = PhotoGridLoaded(updatedPhotos);
        return true;

      case ProfileError(:final message):
        state = PhotoGridError(message);
        await Future.delayed(const Duration(seconds: 2));
        state = PhotoGridLoaded(currentPhotos);
        return false;
    }
  }

  /// Delete a photo.
  Future<bool> deletePhoto(String photoId) async {
    final currentPhotos = switch (state) {
      PhotoGridLoaded(:final photos) => photos,
      _ => <ProfilePhoto>[],
    };

    // Optimistic update - remove from list immediately
    final updatedPhotos = currentPhotos.where((p) => p.id != photoId).toList();
    state = PhotoGridLoaded(updatedPhotos);

    final result = await repository.deleteGridPhoto(uid: uid, photoId: photoId);

    switch (result) {
      case ProfileSuccess():
        return true;

      case ProfileError(:final message):
        // Revert on error
        state = PhotoGridLoaded(currentPhotos);
        state = PhotoGridError(message);
        await Future.delayed(const Duration(seconds: 2));
        state = PhotoGridLoaded(currentPhotos);
        return false;
    }
  }

  /// Set a photo as primary.
  Future<bool> setPrimary(String photoId) async {
    final result = await repository.setPrimaryPhoto(uid: uid, photoId: photoId);

    switch (result) {
      case ProfileSuccess():
        await loadPhotos(); // Reload to get updated isPrimary flags
        return true;
      case ProfileError():
        return false;
    }
  }

  /// Refresh photos.
  Future<void> refresh() => loadPhotos();

  /// Get current photo count.
  int get photoCount => switch (state) {
    PhotoGridLoaded(:final photos) => photos.length,
    PhotoGridUploading(:final photos) => photos.length,
    _ => 0,
  };

  /// Check if can add more photos.
  bool get canAddMore => photoCount < maxPhotos;
}

/// Provider for photo grid controller.
/// Scoped to the current user.
final photoGridControllerProvider =
    StateNotifierProvider<PhotoGridController, PhotoGridState>((ref) {
      final repository = ref.watch(profileRepositoryProvider);
      final user = ref.watch(currentUserProvider);

      if (user == null) {
        throw StateError('User must be authenticated to use photo grid');
      }

      return PhotoGridController(repository: repository, uid: user.uid);
    });

/// Provider for watching grid photos stream (real-time).
final gridPhotosStreamProvider = StreamProvider.autoDispose<List<ProfilePhoto>>(
  (ref) {
    final repository = ref.watch(profileRepositoryProvider);
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return Stream.value([]);
    }

    return repository.watchGridPhotos(uid: user.uid);
  },
);

/// Provider for photo count.
final photoCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final repository = ref.watch(profileRepositoryProvider);
  final user = ref.watch(currentUserProvider);

  if (user == null) return 0;

  final result = await repository.getPhotoCount(uid: user.uid);
  return switch (result) {
    ProfileSuccess(:final data) => data,
    ProfileError() => 0,
  };
});
