import '../entities/user_profile.dart';
import '../entities/profile_photo.dart';

/// Result type for profile operations.
sealed class ProfileResult<T> {
  const ProfileResult();
}

class ProfileSuccess<T> extends ProfileResult<T> {
  const ProfileSuccess(this.data);
  final T data;
}

class ProfileError<T> extends ProfileResult<T> {
  const ProfileError(this.message, [this.code]);
  final String message;
  final String? code;
}

/// Parameters for completing a profile.
class CompleteProfileParams {
  const CompleteProfileParams({
    required this.fullName,
    required this.username,
    required this.birthDate,
    required this.termsAccepted,
    required this.privacyAccepted,
    required this.legalNoticeAccepted,
    this.marketingOptIn = false,
    this.cookiesAccepted = false,
  });

  final String fullName;
  final String username;
  final DateTime birthDate;
  final bool termsAccepted;
  final bool privacyAccepted;
  final bool legalNoticeAccepted;
  final bool marketingOptIn;
  final bool cookiesAccepted;

  UserConsents toConsents() {
    return UserConsents(
      termsAccepted: termsAccepted,
      privacyAccepted: privacyAccepted,
      legalNoticeAccepted: legalNoticeAccepted,
      marketingOptIn: marketingOptIn,
      cookiesAccepted: cookiesAccepted,
    );
  }
}

/// Abstract repository for user profile operations.
/// Domain layer - no implementation details.
abstract class ProfileRepository {
  /// Checks if a username is available.
  Future<ProfileResult<bool>> isUsernameAvailable(String username);

  /// Creates a new user profile (full, with username reservation).
  Future<ProfileResult<void>> createProfile({
    required String uid,
    required String email,
    required String fullName,
    required String username,
    required DateTime birthDate,
    required UserConsents consents,
  });

  /// Ensures a profile exists for the user.
  /// Creates a minimal profile if not exists.
  /// Returns the profile (existing or newly created minimal).
  Future<ProfileResult<UserProfile>> ensureProfileExists({
    required String uid,
    required String email,
  });

  /// Completes an incomplete profile.
  /// Adds fullName, username, birthDate, consents to an existing minimal profile.
  /// Uses transaction to ensure username uniqueness.
  Future<ProfileResult<void>> completeProfile({
    required String uid,
    required CompleteProfileParams params,
  });

  /// Gets a user profile by uid.
  Future<ProfileResult<UserProfile?>> getProfile(String uid);

  /// Watches the current user's profile.
  Stream<UserProfile?> watchMyProfile(String uid);

  /// Updates a user profile (non-immutable fields only).
  Future<ProfileResult<void>> updateProfile({
    required String uid,
    String? fullName,
    String? bio,
    String? photoUrl,
    String? onboardingStep,
    bool? isOnboardingComplete,
    String? gender,
    List<String>? interests,
    String? city,
    String? country,
    double? locationLatitude,
    double? locationLongitude,
  });

  // ============ Storage Operations ============

  /// Upload avatar image and update profile.
  /// Returns download URL on success.
  Future<ProfileResult<String>> uploadAvatar({
    required String uid,
    required String filePath,
    void Function(double progress)? onProgress,
  });

  /// Delete avatar image.
  Future<ProfileResult<void>> deleteAvatar({required String uid});

  // ============ Grid Photos Operations ============

  /// Upload a profile photo (for grid).
  /// Uploads to Storage AND creates Firestore document atomically.
  /// Returns the created ProfilePhoto on success.
  Future<ProfileResult<ProfilePhoto>> uploadGridPhoto({
    required String uid,
    required String filePath,
    void Function(double progress)? onProgress,
  });

  /// Delete a profile photo from grid.
  /// Deletes from both Storage AND Firestore.
  Future<ProfileResult<void>> deleteGridPhoto({
    required String uid,
    required String photoId,
  });

  /// Get all profile photos for a user (from Firestore).
  /// Returns photos ordered by their order field.
  Future<ProfileResult<List<ProfilePhoto>>> listGridPhotos({
    required String uid,
    int? limit,
  });

  /// Watch profile photos for a user (real-time).
  Stream<List<ProfilePhoto>> watchGridPhotos({required String uid});

  /// Reorder photos in grid.
  Future<ProfileResult<void>> reorderGridPhotos({
    required String uid,
    required List<String> orderedPhotoIds,
  });

  /// Set a photo as primary.
  Future<ProfileResult<void>> setPrimaryPhoto({
    required String uid,
    required String photoId,
  });

  /// Get photo count for a user.
  Future<ProfileResult<int>> getPhotoCount({required String uid});

  // ============ Legacy (kept for compatibility) ============

  /// Upload a profile photo (for grid) - legacy method.
  /// @deprecated Use uploadGridPhoto instead.
  Future<ProfileResult<String>> uploadProfilePhoto({
    required String uid,
    required String photoId,
    required String filePath,
    void Function(double progress)? onProgress,
  });

  /// Delete a profile photo - legacy method.
  /// @deprecated Use deleteGridPhoto instead.
  Future<ProfileResult<void>> deleteProfilePhoto({
    required String uid,
    required String photoId,
  });

  /// Get all profile photo URLs for a user - legacy method.
  /// @deprecated Use listGridPhotos instead.
  Future<ProfileResult<List<String>>> getProfilePhotos({required String uid});
}
