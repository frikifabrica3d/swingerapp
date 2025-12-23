import '../repositories/profile_repository.dart';

/// Use case for uploading a profile photo (grid photos).
class UploadProfilePhotoUseCase {
  const UploadProfilePhotoUseCase(this._repository);

  final ProfileRepository _repository;

  /// Upload a profile photo.
  ///
  /// [uid] - User ID
  /// [photoId] - Unique photo ID (use StoragePaths.generatePhotoId())
  /// [filePath] - Local file path
  /// [onProgress] - Optional progress callback (0.0 to 1.0)
  ///
  /// Returns download URL on success.
  Future<ProfileResult<String>> call({
    required String uid,
    required String photoId,
    required String filePath,
    void Function(double progress)? onProgress,
  }) {
    return _repository.uploadProfilePhoto(
      uid: uid,
      photoId: photoId,
      filePath: filePath,
      onProgress: onProgress,
    );
  }
}
