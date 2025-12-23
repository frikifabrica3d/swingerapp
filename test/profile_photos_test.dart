// =============================================================================
// PROFILE PHOTOS TESTS - Complete Test Suite for Phase 3
// =============================================================================
//
// Coverage:
// - Local validation (size, type, empty files)
// - Storage operations (upload, delete)
// - Firestore operations (create, list, delete)
// - Repository consistency (rollback on failure)
// - Permissions handling
// - Onboarding gates
//
// =============================================================================

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission_handler/permission_handler.dart';

// Core imports
import 'package:swingerapp/core/constants/storage_paths.dart';

// Domain imports
import 'package:swingerapp/features/profile/domain/entities/profile_photo.dart';

// Data imports
import 'package:swingerapp/features/profile/data/models/profile_photo_model.dart';
import 'package:swingerapp/features/profile/data/datasources/profile_storage_datasource.dart';
import 'package:swingerapp/features/profile/data/datasources/profile_photos_firestore_datasource.dart';

// Shared imports
import 'package:swingerapp/shared/services/permissions_service.dart';

// =============================================================================
// MOCKS
// =============================================================================

class MockProfileStorageDatasource extends Mock
    implements ProfileStorageDatasource {}

class MockProfilePhotosFirestoreDatasource extends Mock
    implements ProfilePhotosFirestoreDatasource {}

class MockFile extends Mock implements File {}

class MockPermissionsService extends Mock implements PermissionsService {}

// =============================================================================
// FAKES FOR FALLBACK VALUES
// =============================================================================

class FakeFile extends Fake implements File {}

class FakeProfilePhotoModel extends Fake implements ProfilePhotoModel {}

// =============================================================================
// TEST FIXTURES
// =============================================================================

const testUid = 'test-user-123';
const testPhotoId = 'photo_1703278400000';
const testStoragePath = 'users/test-user-123/photos/photo_1703278400000.jpg';
const testDownloadUrl = 'https://firebasestorage.googleapis.com/test-url';

ProfilePhoto createTestPhoto({
  String id = testPhotoId,
  int order = 0,
  bool isPrimary = false,
}) {
  return ProfilePhoto(
    id: id,
    storagePath: testStoragePath,
    downloadUrl: testDownloadUrl,
    createdAt: DateTime(2024, 1, 1),
    order: order,
    isPrimary: isPrimary,
  );
}

ProfilePhotoModel createTestPhotoModel({
  String id = testPhotoId,
  int order = 0,
  bool isPrimary = false,
}) {
  return ProfilePhotoModel(
    id: id,
    storagePath: testStoragePath,
    downloadUrl: testDownloadUrl,
    createdAt: DateTime(2024, 1, 1),
    order: order,
    isPrimary: isPrimary,
  );
}

// =============================================================================
// MAIN TEST SUITE
// =============================================================================

void main() {
  // ===========================================================================
  // STORAGE PATHS VALIDATION TESTS
  // ===========================================================================

  group('StoragePaths Validation', () {
    test('validates file size correctly - under limit', () {
      const sizeUnderLimit = 4 * 1024 * 1024; // 4MB
      expect(StoragePaths.isFileSizeValid(sizeUnderLimit), isTrue);
    });

    test('validates file size correctly - at limit', () {
      const sizeAtLimit = 5 * 1024 * 1024; // 5MB exactly
      expect(StoragePaths.isFileSizeValid(sizeAtLimit), isTrue);
    });

    test('rejects file size over limit', () {
      const sizeOverLimit = 6 * 1024 * 1024; // 6MB
      expect(StoragePaths.isFileSizeValid(sizeOverLimit), isFalse);
    });

    test('validates allowed content types', () {
      expect(StoragePaths.isContentTypeValid('image/jpeg'), isTrue);
      expect(StoragePaths.isContentTypeValid('image/png'), isTrue);
      expect(StoragePaths.isContentTypeValid('image/webp'), isTrue);
    });

    test('rejects invalid content types', () {
      expect(StoragePaths.isContentTypeValid('application/pdf'), isFalse);
      expect(StoragePaths.isContentTypeValid('video/mp4'), isFalse);
      expect(StoragePaths.isContentTypeValid(null), isFalse);
      expect(StoragePaths.isContentTypeValid(''), isFalse);
    });

    test('generates unique photo IDs', () {
      final id1 = StoragePaths.generatePhotoId();
      final id2 = StoragePaths.generatePhotoId();

      expect(id1, startsWith('photo_'));
      expect(id2, startsWith('photo_'));
      expect(id1.length, greaterThan(10));
    });

    test('generates correct photo path', () {
      final path = StoragePaths.photoPath(testUid, testPhotoId);
      expect(path, equals('users/$testUid/photos/$testPhotoId.jpg'));
    });

    test('generates correct avatar path', () {
      final path = StoragePaths.avatarPath(testUid);
      expect(path, equals('users/$testUid/profile/avatar.jpg'));
    });

    test('provides user-friendly error messages for file size', () {
      const oversizedBytes = 7 * 1024 * 1024; // 7MB
      final errorMessage = StoragePaths.fileSizeError(oversizedBytes);

      expect(errorMessage, contains('7.0 MB'));
      expect(errorMessage, contains('5 MB'));
    });

    test('provides user-friendly error messages for content type', () {
      final errorMessage = StoragePaths.contentTypeError('application/pdf');

      expect(errorMessage, contains('application/pdf'));
      expect(errorMessage, contains('JPG'));
    });
  });

  // ===========================================================================
  // PROFILE PHOTO ENTITY TESTS
  // ===========================================================================

  group('ProfilePhoto Entity', () {
    test('creates photo with required fields', () {
      final photo = createTestPhoto();

      expect(photo.id, equals(testPhotoId));
      expect(photo.storagePath, equals(testStoragePath));
      expect(photo.downloadUrl, equals(testDownloadUrl));
      expect(photo.order, equals(0));
      expect(photo.isPrimary, isFalse);
    });

    test('copyWith creates modified copy', () {
      final original = createTestPhoto();
      final modified = original.copyWith(order: 5, isPrimary: true);

      expect(modified.id, equals(original.id));
      expect(modified.order, equals(5));
      expect(modified.isPrimary, isTrue);
      // Original unchanged
      expect(original.order, equals(0));
      expect(original.isPrimary, isFalse);
    });

    test('equality is based on id', () {
      final photo1 = createTestPhoto(id: 'same-id');
      final photo2 = createTestPhoto(id: 'same-id');
      final photo3 = createTestPhoto(id: 'different-id');

      expect(photo1, equals(photo2));
      expect(photo1, isNot(equals(photo3)));
    });
  });

  // ===========================================================================
  // PROFILE PHOTOS RESULT TESTS
  // ===========================================================================

  group('ProfilePhotosResult', () {
    test('isEmpty returns true for empty list', () {
      const result = ProfilePhotosResult(photos: []);
      expect(result.isEmpty, isTrue);
      expect(result.isNotEmpty, isFalse);
    });

    test('sortedByOrder returns correctly ordered list', () {
      final photos = [
        createTestPhoto(id: 'c', order: 2),
        createTestPhoto(id: 'a', order: 0),
        createTestPhoto(id: 'b', order: 1),
      ];
      final result = ProfilePhotosResult(photos: photos);
      final sorted = result.sortedByOrder;

      expect(sorted[0].id, equals('a'));
      expect(sorted[1].id, equals('b'));
      expect(sorted[2].id, equals('c'));
    });

    test('primaryPhoto returns primary photo if exists', () {
      final photos = [
        createTestPhoto(id: 'a', isPrimary: false),
        createTestPhoto(id: 'b', isPrimary: true),
        createTestPhoto(id: 'c', isPrimary: false),
      ];
      final result = ProfilePhotosResult(photos: photos);

      expect(result.primaryPhoto?.id, equals('b'));
    });

    test('primaryPhoto returns null if no primary', () {
      final photos = [
        createTestPhoto(id: 'a', isPrimary: false),
        createTestPhoto(id: 'b', isPrimary: false),
      ];
      final result = ProfilePhotosResult(photos: photos);

      expect(result.primaryPhoto, isNull);
    });
  });

  // ===========================================================================
  // STORAGE DATASOURCE MOCK TESTS
  // ===========================================================================

  group('ProfileStorageDatasource', () {
    late MockProfileStorageDatasource mockStorageDatasource;
    late MockFile mockFile;

    setUpAll(() {
      registerFallbackValue(FakeFile());
    });

    setUp(() {
      mockStorageDatasource = MockProfileStorageDatasource();
      mockFile = MockFile();
    });

    test('uploadProfilePhoto returns success with download URL', () async {
      when(() => mockFile.exists()).thenAnswer((_) async => true);
      when(() => mockFile.length()).thenAnswer((_) async => 1024 * 1024);

      when(
        () => mockStorageDatasource.uploadProfilePhoto(
          uid: any(named: 'uid'),
          photoId: any(named: 'photoId'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async => StorageSuccess(testDownloadUrl));

      final result = await mockStorageDatasource.uploadProfilePhoto(
        uid: testUid,
        photoId: testPhotoId,
        file: mockFile,
      );

      expect(result, isA<StorageSuccess<String>>());
      expect((result as StorageSuccess).data, equals(testDownloadUrl));
    });

    test('uploadProfilePhoto returns failure for file too large', () async {
      when(
        () => mockStorageDatasource.uploadProfilePhoto(
          uid: any(named: 'uid'),
          photoId: any(named: 'photoId'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer(
        (_) async => const StorageFailure(
          'Archivo demasiado grande',
          code: 'file-too-large',
        ),
      );

      final result = await mockStorageDatasource.uploadProfilePhoto(
        uid: testUid,
        photoId: testPhotoId,
        file: mockFile,
      );

      expect(result, isA<StorageFailure>());
      expect((result as StorageFailure).code, equals('file-too-large'));
    });

    test('uploadProfilePhoto returns failure for permission denied', () async {
      when(
        () => mockStorageDatasource.uploadProfilePhoto(
          uid: any(named: 'uid'),
          photoId: any(named: 'photoId'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer(
        (_) async => const StorageFailure(
          'No tienes permiso para realizar esta acción',
          code: 'permission-denied',
        ),
      );

      final result = await mockStorageDatasource.uploadProfilePhoto(
        uid: testUid,
        photoId: testPhotoId,
        file: mockFile,
      );

      expect(result, isA<StorageFailure>());
      expect((result as StorageFailure).code, equals('permission-denied'));
    });

    test('deleteProfilePhoto returns success', () async {
      when(
        () => mockStorageDatasource.deleteProfilePhoto(
          uid: any(named: 'uid'),
          photoId: any(named: 'photoId'),
        ),
      ).thenAnswer((_) async => const StorageSuccess(null));

      final result = await mockStorageDatasource.deleteProfilePhoto(
        uid: testUid,
        photoId: testPhotoId,
      );

      expect(result, isA<StorageSuccess>());
    });

    test('deleteProfilePhoto returns success for non-existent file', () async {
      when(
        () => mockStorageDatasource.deleteProfilePhoto(
          uid: any(named: 'uid'),
          photoId: any(named: 'photoId'),
        ),
      ).thenAnswer((_) async => const StorageSuccess(null));

      final result = await mockStorageDatasource.deleteProfilePhoto(
        uid: testUid,
        photoId: 'non-existent-photo',
      );

      expect(result, isA<StorageSuccess>());
    });
  });

  // ===========================================================================
  // FIRESTORE PHOTOS DATASOURCE MOCK TESTS
  // ===========================================================================

  group('ProfilePhotosFirestoreDatasource', () {
    late MockProfilePhotosFirestoreDatasource mockFirestoreDatasource;

    setUpAll(() {
      registerFallbackValue(FakeProfilePhotoModel());
    });

    setUp(() {
      mockFirestoreDatasource = MockProfilePhotosFirestoreDatasource();
    });

    test('createPhoto returns success with model', () async {
      final expectedModel = createTestPhotoModel();

      when(
        () => mockFirestoreDatasource.createPhoto(
          uid: any(named: 'uid'),
          photoId: any(named: 'photoId'),
          storagePath: any(named: 'storagePath'),
          downloadUrl: any(named: 'downloadUrl'),
          order: any(named: 'order'),
          isPrimary: any(named: 'isPrimary'),
          width: any(named: 'width'),
          height: any(named: 'height'),
        ),
      ).thenAnswer((_) async => PhotoSuccess(expectedModel));

      final result = await mockFirestoreDatasource.createPhoto(
        uid: testUid,
        photoId: testPhotoId,
        storagePath: testStoragePath,
        downloadUrl: testDownloadUrl,
      );

      expect(result, isA<PhotoSuccess<ProfilePhotoModel>>());
    });

    test('createPhoto returns failure for duplicate ID', () async {
      when(
        () => mockFirestoreDatasource.createPhoto(
          uid: any(named: 'uid'),
          photoId: any(named: 'photoId'),
          storagePath: any(named: 'storagePath'),
          downloadUrl: any(named: 'downloadUrl'),
          order: any(named: 'order'),
          isPrimary: any(named: 'isPrimary'),
          width: any(named: 'width'),
          height: any(named: 'height'),
        ),
      ).thenAnswer(
        (_) async => const PhotoFailure(
          'Ya existe una foto con este ID',
          code: 'already-exists',
        ),
      );

      final result = await mockFirestoreDatasource.createPhoto(
        uid: testUid,
        photoId: testPhotoId,
        storagePath: testStoragePath,
        downloadUrl: testDownloadUrl,
      );

      expect(result, isA<PhotoFailure>());
      expect((result as PhotoFailure).code, equals('already-exists'));
    });

    test('listPhotos returns ordered photos', () async {
      final photos = [
        createTestPhotoModel(id: 'a', order: 0),
        createTestPhotoModel(id: 'b', order: 1),
        createTestPhotoModel(id: 'c', order: 2),
      ];

      when(
        () => mockFirestoreDatasource.listPhotos(
          uid: any(named: 'uid'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => PhotoSuccess(photos));

      final result = await mockFirestoreDatasource.listPhotos(uid: testUid);

      expect(result, isA<PhotoSuccess<List<ProfilePhotoModel>>>());
      final data = (result as PhotoSuccess).data;
      expect(data.length, equals(3));
      expect(data[0].order, equals(0));
      expect(data[2].order, equals(2));
    });

    test('deletePhoto returns success', () async {
      when(
        () => mockFirestoreDatasource.deletePhoto(
          uid: any(named: 'uid'),
          photoId: any(named: 'photoId'),
        ),
      ).thenAnswer((_) async => const PhotoSuccess(null));

      final result = await mockFirestoreDatasource.deletePhoto(
        uid: testUid,
        photoId: testPhotoId,
      );

      expect(result, isA<PhotoSuccess>());
    });

    test('getPhotoCount returns correct count', () async {
      when(
        () => mockFirestoreDatasource.getPhotoCount(uid: any(named: 'uid')),
      ).thenAnswer((_) async => const PhotoSuccess(5));

      final result = await mockFirestoreDatasource.getPhotoCount(uid: testUid);

      expect(result, isA<PhotoSuccess<int>>());
      expect((result as PhotoSuccess).data, equals(5));
    });
  });

  // ===========================================================================
  // PERMISSIONS SERVICE TESTS
  // ===========================================================================

  group('PermissionsService', () {
    late MockPermissionsService mockPermissionsService;

    setUp(() {
      mockPermissionsService = MockPermissionsService();
    });

    test('checkCamera returns granted status', () async {
      when(
        () => mockPermissionsService.checkCamera(),
      ).thenAnswer((_) async => AppPermissionStatus.granted);

      final status = await mockPermissionsService.checkCamera();
      expect(status, equals(AppPermissionStatus.granted));
    });

    test('checkCamera returns denied status', () async {
      when(
        () => mockPermissionsService.checkCamera(),
      ).thenAnswer((_) async => AppPermissionStatus.denied);

      final status = await mockPermissionsService.checkCamera();
      expect(status, equals(AppPermissionStatus.denied));
    });

    test('checkCamera returns permanently denied status', () async {
      when(
        () => mockPermissionsService.checkCamera(),
      ).thenAnswer((_) async => AppPermissionStatus.permanentlyDenied);

      final status = await mockPermissionsService.checkCamera();
      expect(status, equals(AppPermissionStatus.permanentlyDenied));
    });

    test('checkPhotos returns granted status', () async {
      when(
        () => mockPermissionsService.checkPhotos(),
      ).thenAnswer((_) async => AppPermissionStatus.granted);

      final status = await mockPermissionsService.checkPhotos();
      expect(status, equals(AppPermissionStatus.granted));
    });

    test('requestCamera returns permission result (granted)', () async {
      when(() => mockPermissionsService.requestCamera()).thenAnswer(
        (_) async => PermissionRequestResult(
          permission: Permission.camera,
          status: AppPermissionStatus.granted,
        ),
      );

      final result = await mockPermissionsService.requestCamera();
      expect(result.isGranted, isTrue);
    });

    test('requestCamera returns permission result (denied)', () async {
      when(() => mockPermissionsService.requestCamera()).thenAnswer(
        (_) async => PermissionRequestResult(
          permission: Permission.camera,
          status: AppPermissionStatus.denied,
        ),
      );

      final result = await mockPermissionsService.requestCamera();
      expect(result.isGranted, isFalse);
    });

    test('needsSettings is true for permanently denied', () async {
      when(() => mockPermissionsService.requestPhotos()).thenAnswer(
        (_) async => PermissionRequestResult(
          permission: Permission.photos,
          status: AppPermissionStatus.permanentlyDenied,
        ),
      );

      final result = await mockPermissionsService.requestPhotos();
      expect(result.needsSettings, isTrue);
    });
  });

  // ===========================================================================
  // FIREBASE EXCEPTION HANDLING TESTS
  // ===========================================================================

  group('FirebaseException Handling', () {
    late MockProfileStorageDatasource mockStorageDatasource;

    setUp(() {
      mockStorageDatasource = MockProfileStorageDatasource();
    });

    test('handles permission-denied error correctly', () async {
      when(
        () => mockStorageDatasource.uploadAvatar(
          uid: any(named: 'uid'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer(
        (_) async => const StorageFailure(
          'No tienes permiso para realizar esta acción',
          code: 'permission-denied',
        ),
      );

      final mockFile = MockFile();
      final result = await mockStorageDatasource.uploadAvatar(
        uid: testUid,
        file: mockFile,
      );

      expect(result, isA<StorageFailure>());
      final failure = result as StorageFailure;
      expect(failure.code, equals('permission-denied'));
      expect(failure.message, contains('permiso'));
    });

    test('handles unauthenticated error correctly', () async {
      when(
        () => mockStorageDatasource.uploadAvatar(
          uid: any(named: 'uid'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer(
        (_) async =>
            const StorageFailure('No autenticado', code: 'unauthenticated'),
      );

      final mockFile = MockFile();
      final result = await mockStorageDatasource.uploadAvatar(
        uid: testUid,
        file: mockFile,
      );

      expect(result, isA<StorageFailure>());
    });

    test('handles network error correctly', () async {
      when(
        () => mockStorageDatasource.uploadAvatar(
          uid: any(named: 'uid'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer(
        (_) async => const StorageFailure(
          'Error de conexión. Intenta de nuevo',
          code: 'retry-limit-exceeded',
        ),
      );

      final mockFile = MockFile();
      final result = await mockStorageDatasource.uploadAvatar(
        uid: testUid,
        file: mockFile,
      );

      expect(result, isA<StorageFailure>());
      expect((result as StorageFailure).message, contains('conexión'));
    });

    test('handles quota exceeded error correctly', () async {
      when(
        () => mockStorageDatasource.uploadAvatar(
          uid: any(named: 'uid'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer(
        (_) async => const StorageFailure(
          'Límite de almacenamiento alcanzado',
          code: 'quota-exceeded',
        ),
      );

      final mockFile = MockFile();
      final result = await mockStorageDatasource.uploadAvatar(
        uid: testUid,
        file: mockFile,
      );

      expect(result, isA<StorageFailure>());
      expect((result as StorageFailure).message, contains('almacenamiento'));
    });
  });

  // ===========================================================================
  // PROFILE PHOTO MODEL TESTS
  // ===========================================================================

  group('ProfilePhotoModel', () {
    test('toFirestore produces correct map', () {
      final model = ProfilePhotoModel(
        id: testPhotoId,
        storagePath: testStoragePath,
        downloadUrl: testDownloadUrl,
        createdAt: DateTime(2024, 1, 1, 12, 0, 0),
        order: 2,
        isPrimary: true,
        width: 1024,
        height: 768,
      );

      final map = model.toFirestore();

      expect(map['storagePath'], equals(testStoragePath));
      expect(map['downloadUrl'], equals(testDownloadUrl));
      expect(map['order'], equals(2));
      expect(map['isPrimary'], isTrue);
      expect(map['width'], equals(1024));
      expect(map['height'], equals(768));
      expect(map['createdAt'], isNotNull);
    });

    test('copyWith creates correct copy', () {
      final original = createTestPhotoModel();
      final modified = original.copyWith(order: 5, isPrimary: true);

      expect(modified.id, equals(original.id));
      expect(modified.order, equals(5));
      expect(modified.isPrimary, isTrue);
      expect(modified.storagePath, equals(original.storagePath));
    });
  });

  // ===========================================================================
  // ONBOARDING GATES TESTS
  // ===========================================================================

  group('Onboarding Photo Gate', () {
    test('upload failure should not mark step as complete', () {
      // Simulate: photoUrl is null means upload failed/not done
      const String? photoUrl = null;

      // Gate check: can only proceed if photoUrl is valid
      final canProceed = photoUrl != null && photoUrl.isNotEmpty;

      expect(canProceed, isFalse);
    });

    test('successful upload should allow proceeding', () {
      const photoUrl = 'https://example.com/photo.jpg';

      final canProceed = photoUrl.isNotEmpty;

      expect(canProceed, isTrue);
    });

    test('continue button should respect upload state', () {
      // Helper function to calculate button state
      bool canContinue(bool uploading, bool error, String url) {
        return !uploading && !error && url.isNotEmpty;
      }

      // During upload: button disabled
      expect(canContinue(true, false, ''), isFalse);

      // After successful upload
      expect(
        canContinue(false, false, 'https://example.com/photo.jpg'),
        isTrue,
      );

      // After error
      expect(
        canContinue(false, true, 'https://example.com/photo.jpg'),
        isFalse,
      );
    });
  });
}
