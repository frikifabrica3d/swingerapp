import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../domain/entities/user_profile.dart';
import '../models/user_profile_model.dart';

/// Exception thrown when username is already taken.
class UsernameAlreadyTakenException implements Exception {
  const UsernameAlreadyTakenException(this.username);
  final String username;

  @override
  String toString() => 'Username @$username is already taken.';
}

/// Firestore data source for user profiles.
/// Uses transactions for race-safe username registration.
class ProfileFirestoreDatasource {
  ProfileFirestoreDatasource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Reference to users collection.
  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection(FirestorePaths.users);

  /// Reference to usernames collection (for uniqueness).
  CollectionReference<Map<String, dynamic>> get _usernamesCollection =>
      _firestore.collection(FirestorePaths.usernames);

  /// Checks if a username is available (non-transactional, for UI hints only).
  /// Note: This is NOT race-safe. Use createProfileAtomic for actual registration.
  Future<bool> isUsernameAvailable(String username) async {
    final usernameLower = username.toLowerCase().trim();
    final doc = await _usernamesCollection.doc(usernameLower).get();
    return !doc.exists;
  }

  /// Creates a new user profile with username reservation atomically.
  /// Uses Firestore transaction to prevent race conditions.
  ///
  /// Throws [UsernameAlreadyTakenException] if username is already taken.
  /// Throws [FirebaseException] for other Firestore errors.
  Future<void> createProfileAtomic({
    required String uid,
    required String email,
    required String fullName,
    required String username,
    required DateTime birthDate,
    required UserConsents consents,
  }) async {
    final usernameLower = username.toLowerCase().trim();
    final usernameDocRef = _usernamesCollection.doc(usernameLower);
    final userDocRef = _usersCollection.doc(uid);

    await _firestore.runTransaction<void>((transaction) async {
      // 1. Check if username already exists (inside transaction = race-safe)
      final usernameSnapshot = await transaction.get(usernameDocRef);

      if (usernameSnapshot.exists) {
        throw UsernameAlreadyTakenException(usernameLower);
      }

      // 2. Check if user profile already exists (prevent duplicate creation)
      final userSnapshot = await transaction.get(userDocRef);

      if (userSnapshot.exists) {
        throw FirebaseException(
          plugin: 'firestore',
          code: 'already-exists',
          message: 'User profile already exists.',
        );
      }

      // 3. Create username registry entry
      transaction.set(usernameDocRef, {
        'uid': uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 4. Create user profile
      final profileModel = UserProfileModel(
        uid: uid,
        email: email,
        fullName: fullName,
        username: usernameLower,
        birthDate: birthDate,
        createdAt: DateTime.now(), // Will be overwritten by serverTimestamp
        isAdultVerified: true, // Already validated age >= 18
        onboardingStep: 'start',
        isOnboardingComplete: false,
        consents: consents,
      );

      transaction.set(userDocRef, profileModel.toMap(useServerTimestamp: true));
    });
  }

  /// Completes an incomplete profile by adding missing fields.
  /// Uses transaction to ensure username uniqueness.
  ///
  /// Throws [UsernameAlreadyTakenException] if username is already taken.
  Future<void> completeProfileAtomic({
    required String uid,
    required String fullName,
    required String username,
    required DateTime birthDate,
    required UserConsents consents,
  }) async {
    final usernameLower = username.toLowerCase().trim();
    final usernameDocRef = _usernamesCollection.doc(usernameLower);
    final userDocRef = _usersCollection.doc(uid);

    await _firestore.runTransaction<void>((transaction) async {
      // 1. Check if username already exists
      final usernameSnapshot = await transaction.get(usernameDocRef);

      if (usernameSnapshot.exists) {
        // Check if it's our own username (edge case: completing same profile twice)
        final existingUid = usernameSnapshot.data()?['uid'] as String?;
        if (existingUid != uid) {
          throw UsernameAlreadyTakenException(usernameLower);
        }
      }

      // 2. Verify user profile exists
      final userSnapshot = await transaction.get(userDocRef);

      if (!userSnapshot.exists) {
        throw FirebaseException(
          plugin: 'firestore',
          code: 'not-found',
          message: 'User profile not found.',
        );
      }

      // 3. Reserve username if not already reserved
      if (!usernameSnapshot.exists) {
        transaction.set(usernameDocRef, {
          'uid': uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      // 4. Update user profile with complete data
      transaction.update(userDocRef, {
        'fullName': fullName,
        'username': usernameLower,
        'birthDate': Timestamp.fromDate(birthDate),
        'isAdultVerified': true,
        'onboardingStep': 'start',
        'consents': UserConsentsModel.fromEntity(
          consents,
        ).toMap(useServerTimestamp: true),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Gets a user profile by uid.
  Future<UserProfile?> getProfile(String uid) async {
    final doc = await _usersCollection.doc(uid).get();
    if (!doc.exists) return null;
    return UserProfileModel.fromFirestore(doc).toEntity();
  }

  /// Watches a user profile.
  Stream<UserProfile?> watchProfile(String uid) {
    return _usersCollection.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserProfileModel.fromFirestore(doc).toEntity();
    });
  }

  /// Creates a minimal profile (for existing auth users without profile).
  /// Does NOT reserve username (user must complete profile later).
  Future<void> createMinimalProfile({
    required String uid,
    required String email,
  }) async {
    final existingDoc = await _usersCollection.doc(uid).get();
    if (existingDoc.exists) return; // Profile already exists

    await _usersCollection.doc(uid).set({
      'uid': uid,
      'email': email,
      'fullName': '',
      'username': '',
      'birthDate': null,
      'createdAt': FieldValue.serverTimestamp(),
      'isAdultVerified': false,
      'onboardingStep': 'profile_incomplete',
      'isOnboardingComplete': false,
      'consents': null,
    });
  }

  /// Updates a user profile.
  /// Note: username and birthDate should NOT be updated after initial setup.
  Future<void> updateProfile({
    required String uid,
    Map<String, dynamic>? updates,
  }) async {
    if (updates == null || updates.isEmpty) return;

    // Protect immutable fields after profile is complete
    updates.remove('uid');
    updates.remove('createdAt');

    await _usersCollection.doc(uid).update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Deletes a username reservation (for rollback).
  Future<void> deleteUsernameReservation(String username) async {
    final usernameLower = username.toLowerCase().trim();
    try {
      await _usernamesCollection.doc(usernameLower).delete();
    } catch (_) {
      // Best effort cleanup
    }
  }

  /// Deletes a user profile (for rollback).
  Future<void> deleteProfile(String uid) async {
    try {
      await _usersCollection.doc(uid).delete();
    } catch (_) {
      // Best effort cleanup
    }
  }

  /// Rollback helper: delete both profile and username reservation.
  Future<void> rollbackProfileCreation(String uid, String username) async {
    await Future.wait([
      deleteProfile(uid),
      deleteUsernameReservation(username),
    ]);
  }
}
