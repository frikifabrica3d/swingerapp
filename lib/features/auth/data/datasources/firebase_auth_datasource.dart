import 'package:firebase_auth/firebase_auth.dart' as firebase;

import '../../domain/entities/auth_user.dart';
import '../mappers/auth_mapper.dart';

/// Firebase Auth data source.
/// Handles all Firebase Auth operations.
class FirebaseAuthDatasource {
  FirebaseAuthDatasource({firebase.FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? firebase.FirebaseAuth.instance;

  final firebase.FirebaseAuth _firebaseAuth;

  /// Stream of auth state changes.
  Stream<AuthUser?> get authStateChanges {
    return _firebaseAuth.authStateChanges().map(AuthMapper.fromFirebaseUser);
  }

  /// Get current user.
  AuthUser? get currentUser {
    return AuthMapper.fromFirebaseUser(_firebaseAuth.currentUser);
  }

  /// Sign in with email and password.
  /// Throws FirebaseAuthException on failure.
  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw firebase.FirebaseAuthException(
        code: 'user-not-found',
        message: 'Sign in succeeded but no user returned.',
      );
    }

    return AuthMapper.fromFirebaseUser(user)!;
  }

  /// Create new user with email and password.
  /// Throws FirebaseAuthException on failure.
  Future<AuthUser> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw firebase.FirebaseAuthException(
        code: 'signup-failed',
        message: 'Sign up succeeded but no user returned.',
      );
    }

    return AuthMapper.fromFirebaseUser(user)!;
  }

  /// Sign out.
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
