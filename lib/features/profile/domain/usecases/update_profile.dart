import '../repositories/profile_repository.dart';

/// Use case for updating the current user's profile.
/// Allows updating mutable fields like fullName, bio, etc.
class UpdateProfileUseCase {
  const UpdateProfileUseCase(this._repository);

  final ProfileRepository _repository;

  /// Update profile fields.
  ///
  /// [uid] - The user's ID
  /// [fullName] - Optional new full name
  /// [bio] - Optional new bio
  /// [photoUrl] - Optional new photo URL
  /// [gender] - Optional new gender
  /// [interests] - Optional new interests list
  /// [city] - Optional new city
  /// [country] - Optional new country
  /// [locationLatitude] - Optional new latitude
  /// [locationLongitude] - Optional new longitude
  ///
  /// Returns ProfileResult indicating success or error.
  /// Only non-null parameters will be updated.
  Future<ProfileResult<void>> call({
    required String uid,
    String? fullName,
    String? bio,
    String? photoUrl,
    String? gender,
    List<String>? interests,
    String? city,
    String? country,
    double? locationLatitude,
    double? locationLongitude,
  }) {
    return _repository.updateProfile(
      uid: uid,
      fullName: fullName,
      bio: bio,
      photoUrl: photoUrl,
      gender: gender,
      interests: interests,
      city: city,
      country: country,
      locationLatitude: locationLatitude,
      locationLongitude: locationLongitude,
    );
  }
}
