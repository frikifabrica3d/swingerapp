import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ============================================================
/// Firebase Providers
/// ============================================================
/// Centralized Firebase service instances.
/// These should be used throughout the app instead of direct access.
/// This ensures single instances and makes testing easier.
/// ============================================================

/// Provider for FirebaseAuth instance.
/// Use this instead of FirebaseAuth.instance directly.
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Provider for FirebaseFirestore instance.
/// Use this instead of FirebaseFirestore.instance directly.
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Provider for FirebaseStorage instance.
/// Use this instead of FirebaseStorage.instance directly.
final firebaseStorageProvider = Provider<FirebaseStorage>((ref) {
  return FirebaseStorage.instance;
});

/// Current authenticated user stream.
/// Emits null when not authenticated.
final authStateChangesProvider = StreamProvider<User?>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return auth.authStateChanges();
});

/// Firebase current authenticated user (nullable).
/// Synchronous access to Firebase User, may be null initially.
/// Note: Use currentUserProvider from auth_state_provider for domain AuthUser.
final firebaseUserProvider = Provider<User?>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return auth.currentUser;
});

/// Current Firebase user ID (nullable).
/// Returns null if not authenticated.
/// Note: Consider using currentUserProvider.uid from auth_state_provider.
final firebaseUserIdProvider = Provider<String?>((ref) {
  final user = ref.watch(firebaseUserProvider);
  return user?.uid;
});
