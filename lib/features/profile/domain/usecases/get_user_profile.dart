import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

/// Use case for getting another user's profile (public view).
/// This is different from GetMyProfile which streams the current user's profile.
class GetUserProfileUseCase {
  const GetUserProfileUseCase(this._repository);

  final ProfileRepository _repository;

  /// Get a user profile by UID.
  ///
  /// [uid] - The user ID to fetch
  ///
  /// Returns ProfileResult with UserProfile or error.
  /// Returns null if profile doesn't exist.
  Future<ProfileResult<UserProfile?>> call(String uid) {
    return _repository.getProfile(uid);
  }
}
