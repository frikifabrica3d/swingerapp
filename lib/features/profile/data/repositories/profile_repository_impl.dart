import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/storage_paths.dart';
import '../../domain/entities/profile_photo.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_firestore_datasource.dart';
import '../datasources/profile_photos_firestore_datasource.dart';
import '../datasources/profile_storage_datasource.dart';
import '../mappers/profile_photo_mapper.dart';

/// Implementation of ProfileRepository using Firestore and Storage.
/// Uses transactions for race-safe username registration.
class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    ProfileFirestoreDatasource? firestoreDatasource,
    ProfileStorageDatasource? storageDatasource,
    ProfilePhotosFirestoreDatasource? photosDatasource,
  }) : _firestoreDatasource =
           firestoreDatasource ?? ProfileFirestoreDatasource(),
       _storageDatasource = storageDatasource ?? ProfileStorageDatasource(),
       _photosDatasource =
           photosDatasource ?? ProfilePhotosFirestoreDatasource();

  final ProfileFirestoreDatasource _firestoreDatasource;
  final ProfileStorageDatasource _storageDatasource;
  final ProfilePhotosFirestoreDatasource _photosDatasource;

  @override
  Future<ProfileResult<bool>> isUsernameAvailable(String username) async {
    try {
      final isAvailable = await _firestoreDatasource.isUsernameAvailable(
        username,
      );
      return ProfileSuccess(isAvailable);
    } on FirebaseException catch (e) {
      return ProfileError(e.message ?? 'Failed to check username', e.code);
    } catch (e) {
      return ProfileError(e.toString());
    }
  }

  @override
  Future<ProfileResult<void>> createProfile({
    required String uid,
    required String email,
    required String fullName,
    required String username,
    required DateTime birthDate,
    required UserConsents consents,
  }) async {
    try {
      await _firestoreDatasource.createProfileAtomic(
        uid: uid,
        email: email,
        fullName: fullName,
        username: username,
        birthDate: birthDate,
        consents: consents,
      );

      return const ProfileSuccess(null);
    } on UsernameAlreadyTakenException catch (e) {
      return ProfileError(
        'Username @${e.username} is already taken. Please choose another.',
        'username-taken',
      );
    } on FirebaseException catch (e) {
      if (e.code == 'already-exists') {
        return ProfileError('Profile already exists.', e.code);
      }
      return ProfileError(e.message ?? 'Failed to create profile', e.code);
    } catch (e) {
      return ProfileError(e.toString());
    }
  }

  @override
  Future<ProfileResult<void>> completeProfile({
    required String uid,
    required CompleteProfileParams params,
  }) async {
    try {
      await _firestoreDatasource.completeProfileAtomic(
        uid: uid,
        fullName: params.fullName,
        username: params.username,
        birthDate: params.birthDate,
        consents: params.toConsents(),
      );

      return const ProfileSuccess(null);
    } on UsernameAlreadyTakenException catch (e) {
      return ProfileError(
        'Username @${e.username} is already taken. Please choose another.',
        'username-taken',
      );
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        return ProfileError('Profile not found. Please sign in again.', e.code);
      }
      return ProfileError(e.message ?? 'Failed to complete profile', e.code);
    } catch (e) {
      return ProfileError(e.toString());
    }
  }

  @override
  Future<ProfileResult<UserProfile>> ensureProfileExists({
    required String uid,
    required String email,
  }) async {
    try {
      var profile = await _firestoreDatasource.getProfile(uid);

      if (profile == null) {
        await _firestoreDatasource.createMinimalProfile(uid: uid, email: email);
        profile = UserProfile.minimal(uid: uid, email: email);
      }

      return ProfileSuccess(profile);
    } on FirebaseException catch (e) {
      return ProfileError(e.message ?? 'Failed to ensure profile', e.code);
    } catch (e) {
      return ProfileError(e.toString());
    }
  }

  @override
  Future<ProfileResult<UserProfile?>> getProfile(String uid) async {
    try {
      final profile = await _firestoreDatasource.getProfile(uid);
      return ProfileSuccess(profile);
    } on FirebaseException catch (e) {
      return ProfileError(e.message ?? 'Failed to get profile', e.code);
    } catch (e) {
      return ProfileError(e.toString());
    }
  }

  @override
  Stream<UserProfile?> watchMyProfile(String uid) {
    return _firestoreDatasource.watchProfile(uid);
  }

  @override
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
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (fullName != null) updates['fullName'] = fullName;
      if (bio != null) updates['bio'] = bio;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;
      if (onboardingStep != null) updates['onboardingStep'] = onboardingStep;
      if (isOnboardingComplete != null) {
        updates['isOnboardingComplete'] = isOnboardingComplete;
      }
      if (gender != null) updates['gender'] = gender;
      if (interests != null) updates['interests'] = interests;
      if (city != null) updates['city'] = city;
      if (country != null) updates['country'] = country;
      if (locationLatitude != null) {
        updates['locationLatitude'] = locationLatitude;
      }
      if (locationLongitude != null) {
        updates['locationLongitude'] = locationLongitude;
      }

      await _firestoreDatasource.updateProfile(uid: uid, updates: updates);
      return const ProfileSuccess(null);
    } on FirebaseException catch (e) {
      return ProfileError(e.message ?? 'Failed to update profile', e.code);
    } catch (e) {
      return ProfileError(e.toString());
    }
  }

  // ============ Storage Operations ============

  @override
  Future<ProfileResult<String>> uploadAvatar({
    required String uid,
    required String filePath,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final file = File(filePath);
      final result = await _storageDatasource.uploadAvatar(
        uid: uid,
        file: file,
        onProgress: onProgress,
      );

      switch (result) {
        case StorageSuccess(:final data):
          // Update Firestore with new photoUrl
          await _firestoreDatasource.updateProfile(
            uid: uid,
            updates: {'photoUrl': data},
          );
          return ProfileSuccess(data);
        case StorageFailure(:final message, :final code):
          return ProfileError(message, code);
      }
    } catch (e) {
      return ProfileError('Error uploading avatar: $e');
    }
  }

  @override
  Future<ProfileResult<void>> deleteAvatar({required String uid}) async {
    try {
      final result = await _storageDatasource.deleteAvatar(uid: uid);

      switch (result) {
        case StorageSuccess():
          // Remove photoUrl from Firestore
          await _firestoreDatasource.updateProfile(
            uid: uid,
            updates: {'photoUrl': null},
          );
          return const ProfileSuccess(null);
        case StorageFailure(:final message, :final code):
          return ProfileError(message, code);
      }
    } catch (e) {
      return ProfileError('Error deleting avatar: $e');
    }
  }

  @override
  Future<ProfileResult<String>> uploadProfilePhoto({
    required String uid,
    required String photoId,
    required String filePath,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final file = File(filePath);
      final result = await _storageDatasource.uploadProfilePhoto(
        uid: uid,
        photoId: photoId,
        file: file,
        onProgress: onProgress,
      );

      switch (result) {
        case StorageSuccess(:final data):
          return ProfileSuccess(data);
        case StorageFailure(:final message, :final code):
          return ProfileError(message, code);
      }
    } catch (e) {
      return ProfileError('Error uploading photo: $e');
    }
  }

  @override
  Future<ProfileResult<void>> deleteProfilePhoto({
    required String uid,
    required String photoId,
  }) async {
    try {
      final result = await _storageDatasource.deleteProfilePhoto(
        uid: uid,
        photoId: photoId,
      );

      switch (result) {
        case StorageSuccess():
          return const ProfileSuccess(null);
        case StorageFailure(:final message, :final code):
          return ProfileError(message, code);
      }
    } catch (e) {
      return ProfileError('Error deleting photo: $e');
    }
  }

  @override
  Future<ProfileResult<List<String>>> getProfilePhotos({
    required String uid,
  }) async {
    try {
      final result = await _storageDatasource.listProfilePhotos(uid: uid);

      switch (result) {
        case StorageSuccess(:final data):
          return ProfileSuccess(data);
        case StorageFailure(:final message, :final code):
          return ProfileError(message, code);
      }
    } catch (e) {
      return ProfileError('Error loading photos: $e');
    }
  }

  // ============ Grid Photos Operations ============

  @override
  Future<ProfileResult<ProfilePhoto>> uploadGridPhoto({
    required String uid,
    required String filePath,
    void Function(double progress)? onProgress,
  }) async {
    // Generate unique photo ID
    final photoId = StoragePaths.generatePhotoId();
    final storagePath = StoragePaths.photoPath(uid, photoId);

    try {
      final file = File(filePath);

      // Step 1: Upload to Storage
      final storageResult = await _storageDatasource.uploadProfilePhoto(
        uid: uid,
        photoId: photoId,
        file: file,
        onProgress: onProgress,
      );

      switch (storageResult) {
        case StorageFailure(:final message, :final code):
          return ProfileError(message, code);

        case StorageSuccess(:final data):
          final downloadUrl = data;

          // Step 2: Create Firestore document (only if Storage succeeded)
          final firestoreResult = await _photosDatasource.createPhoto(
            uid: uid,
            photoId: photoId,
            storagePath: storagePath,
            downloadUrl: downloadUrl,
          );

          switch (firestoreResult) {
            case PhotoFailure(:final message, :final code):
              // Rollback: delete from Storage if Firestore failed
              await _storageDatasource.deleteProfilePhoto(
                uid: uid,
                photoId: photoId,
              );
              return ProfileError(message, code);

            case PhotoSuccess(:final data):
              return ProfileSuccess(ProfilePhotoMapper.toEntity(data));
          }
      }
    } catch (e) {
      return ProfileError('Error uploading photo: $e');
    }
  }

  @override
  Future<ProfileResult<void>> deleteGridPhoto({
    required String uid,
    required String photoId,
  }) async {
    try {
      // Step 1: Delete from Firestore first (source of truth)
      final firestoreResult = await _photosDatasource.deletePhoto(
        uid: uid,
        photoId: photoId,
      );

      if (firestoreResult case PhotoFailure(:final message, :final code)) {
        return ProfileError(message, code);
      }

      // Step 2: Delete from Storage (best effort - doc is already gone)
      await _storageDatasource.deleteProfilePhoto(uid: uid, photoId: photoId);

      return const ProfileSuccess(null);
    } catch (e) {
      return ProfileError('Error deleting photo: $e');
    }
  }

  @override
  Future<ProfileResult<List<ProfilePhoto>>> listGridPhotos({
    required String uid,
    int? limit,
  }) async {
    try {
      final result = await _photosDatasource.listPhotos(uid: uid, limit: limit);

      switch (result) {
        case PhotoSuccess(:final data):
          return ProfileSuccess(ProfilePhotoMapper.toEntityList(data));
        case PhotoFailure(:final message, :final code):
          return ProfileError(message, code);
      }
    } catch (e) {
      return ProfileError('Error listing photos: $e');
    }
  }

  @override
  Stream<List<ProfilePhoto>> watchGridPhotos({required String uid}) {
    return _photosDatasource
        .watchPhotos(uid: uid)
        .map((models) => ProfilePhotoMapper.toEntityList(models));
  }

  @override
  Future<ProfileResult<void>> reorderGridPhotos({
    required String uid,
    required List<String> orderedPhotoIds,
  }) async {
    try {
      final result = await _photosDatasource.reorderPhotos(
        uid: uid,
        orderedIds: orderedPhotoIds,
      );

      switch (result) {
        case PhotoSuccess():
          return const ProfileSuccess(null);
        case PhotoFailure(:final message, :final code):
          return ProfileError(message, code);
      }
    } catch (e) {
      return ProfileError('Error reordering photos: $e');
    }
  }

  @override
  Future<ProfileResult<void>> setPrimaryPhoto({
    required String uid,
    required String photoId,
  }) async {
    try {
      final result = await _photosDatasource.setPrimaryPhoto(
        uid: uid,
        photoId: photoId,
      );

      switch (result) {
        case PhotoSuccess():
          return const ProfileSuccess(null);
        case PhotoFailure(:final message, :final code):
          return ProfileError(message, code);
      }
    } catch (e) {
      return ProfileError('Error setting primary photo: $e');
    }
  }

  @override
  Future<ProfileResult<int>> getPhotoCount({required String uid}) async {
    try {
      final result = await _photosDatasource.getPhotoCount(uid: uid);

      switch (result) {
        case PhotoSuccess(:final data):
          return ProfileSuccess(data);
        case PhotoFailure(:final message, :final code):
          return ProfileError(message, code);
      }
    } catch (e) {
      return ProfileError('Error counting photos: $e');
    }
  }

  /// Rollback helper: delete profile and username reservation.
  Future<void> rollbackProfileCreation(String uid, String username) async {
    await _firestoreDatasource.rollbackProfileCreation(uid, username);
  }
}
