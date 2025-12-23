import '../repositories/profile_repository.dart';

/// Use case for uploading avatar image.
class UploadAvatarUseCase {
  const UploadAvatarUseCase(this._repository);

  final ProfileRepository _repository;

  /// Upload avatar and update profile.
  ///
  /// [uid] - User ID
  /// [filePath] - Local file path
  /// [onProgress] - Optional progress callback (0.0 to 1.0)
  ///
  /// Returns download URL on success.
  Future<ProfileResult<String>> call({
    required String uid,
    required String filePath,
    void Function(double progress)? onProgress,
  }) {
    return _repository.uploadAvatar(
      uid: uid,
      filePath: filePath,
      onProgress: onProgress,
    );
  }
}
