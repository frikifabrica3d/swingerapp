import '../repositories/profile_repository.dart';

/// Use case for deleting profile photos (avatar or grid photos).
class DeleteProfilePhotoUseCase {
  const DeleteProfilePhotoUseCase(this._repository);

  final ProfileRepository _repository;

  /// Delete avatar image.
  Future<ProfileResult<void>> deleteAvatar({required String uid}) {
    return _repository.deleteAvatar(uid: uid);
  }

  /// Delete a profile photo from grid.
  Future<ProfileResult<void>> deletePhoto({
    required String uid,
    required String photoId,
  }) {
    return _repository.deleteProfilePhoto(uid: uid, photoId: photoId);
  }
}
