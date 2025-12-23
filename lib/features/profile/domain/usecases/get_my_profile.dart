import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

/// Use case for watching the current user's profile in real-time.
/// Returns a stream that emits updates when the profile changes in Firestore.
class GetMyProfileUseCase {
  const GetMyProfileUseCase(this._repository);

  final ProfileRepository _repository;

  /// Watch the current user's profile.
  ///
  /// [uid] - The current user's ID
  ///
  /// Returns a stream that emits UserProfile updates or null if not found.
  /// The stream automatically updates when profile data changes in Firestore.
  Stream<UserProfile?> call(String uid) {
    return _repository.watchMyProfile(uid);
  }
}
