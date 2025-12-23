import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;

import '../../domain/repositories/auth_repository.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../profile/data/repositories/profile_repository_impl.dart';
import '../../../notifications/data/datasources/fcm_datasource.dart';
import '../../../notifications/presentation/providers/fcm_provider.dart';
import 'auth_state_provider.dart';

/// Parameters for sign up with full profile.
class SignUpParams {
  const SignUpParams({
    required this.email,
    required this.password,
    required this.fullName,
    required this.username,
    required this.birthDate,
    required this.termsAccepted,
    required this.privacyAccepted,
    required this.legalNoticeAccepted,
    this.marketingOptIn = false,
    this.cookiesAccepted = false,
  });

  final String email;
  final String password;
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

/// UI state for authentication operations.
sealed class AuthUiState {
  const AuthUiState();
}

class AuthUiInitial extends AuthUiState {
  const AuthUiInitial();
}

class AuthUiLoading extends AuthUiState {
  const AuthUiLoading([this.message]);
  final String? message;
}

class AuthUiSuccess extends AuthUiState {
  const AuthUiSuccess([this.message]);
  final String? message;
}

class AuthUiError extends AuthUiState {
  const AuthUiError(this.message, [this.field]);
  final String message;
  final String? field; // Optional: which field the error is about
}

/// Controller for authentication UI actions.
class AuthController extends StateNotifier<AuthUiState> {
  AuthController(
    this._authRepository,
    this._profileRepository,
    this._fcmDatasource,
  ) : super(const AuthUiInitial());

  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;
  final FCMDatasource _fcmDatasource;

  /// Sign in with email and password.
  Future<bool> signIn({required String email, required String password}) async {
    state = const AuthUiLoading('Signing in...');

    final result = await _authRepository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    switch (result) {
      case AuthSuccess(:final data):
        // Ensure profile exists
        await _profileRepository.ensureProfileExists(
          uid: data.uid,
          email: data.email,
        );
        // Save FCM Token
        await _fcmDatasource.saveToken(data.uid);

        state = const AuthUiSuccess('Signed in successfully!');
        return true;
      case AuthError(:final message):
        state = AuthUiError(message);
        return false;
    }
  }

  /// Sign up with full profile data.
  /// Uses atomic transaction for race-safe username registration.
  Future<bool> signUpWithProfile(SignUpParams params) async {
    state = const AuthUiLoading('Creating account...');

    // 1. Create Firebase Auth user first
    final authResult = await _authRepository.signUpWithEmailAndPassword(
      email: params.email,
      password: params.password,
    );

    switch (authResult) {
      case AuthError(:final message):
        state = AuthUiError(message);
        return false;

      case AuthSuccess(:final data):
        state = const AuthUiLoading('Setting up profile...');

        // 2. Create Firestore profile + username atomically (race-safe)
        final profileResult = await _profileRepository.createProfile(
          uid: data.uid,
          email: data.email,
          fullName: params.fullName,
          username: params.username,
          birthDate: params.birthDate,
          consents: params.toConsents(),
        );

        switch (profileResult) {
          case ProfileSuccess():
            // Save FCM Token on successful signup
            await _fcmDatasource.saveToken(data.uid);

            state = const AuthUiSuccess('Account created successfully!');
            return true;

          case ProfileError(:final message, :final code):
            // Rollback: sign out and try to delete the auth user
            await _attemptRollback(data.uid, params.username);

            // Return user-friendly error based on code
            if (code == 'username-taken') {
              state = AuthUiError(message, 'username');
            } else {
              state = AuthUiError('Failed to create profile: $message');
            }
            return false;
        }
    }
  }

  /// Attempts to rollback a failed registration.
  Future<void> _attemptRollback(String uid, String username) async {
    try {
      // Try to delete the Firebase Auth user
      final currentUser = firebase.FirebaseAuth.instance.currentUser;
      if (currentUser != null && currentUser.uid == uid) {
        await currentUser.delete();
      } else {
        // Can't delete user, just sign out
        await _authRepository.signOut();
      }

      // Cleanup any partially created profile/username docs
      final repo = _profileRepository;
      if (repo is ProfileRepositoryImpl) {
        await repo.rollbackProfileCreation(uid, username);
      }
    } catch (e) {
      // Best effort cleanup - log for debugging
      // In production, this should be logged to crash reporting
      // ignore: avoid_print
      print('Rollback failed: $e');

      // Ensure we're signed out even if delete failed
      try {
        await _authRepository.signOut();
      } catch (_) {}
    }
  }

  /// Sign out.
  Future<void> signOut() async {
    state = const AuthUiLoading('Signing out...');

    final currentUser = firebase.FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      // Delete FCM token before full signout
      await _fcmDatasource.deleteToken(currentUser.uid);
    }

    final result = await _authRepository.signOut();

    switch (result) {
      case AuthSuccess():
        state = const AuthUiSuccess('Signed out successfully!');
      case AuthError(:final message):
        state = AuthUiError(message);
    }
  }

  /// Reset state to initial.
  void reset() {
    state = const AuthUiInitial();
  }
}

/// Provider for auth controller.
final authControllerProvider =
    StateNotifierProvider<AuthController, AuthUiState>((ref) {
      final authRepository = ref.watch(authRepositoryProvider);
      final profileRepository = ProfileRepositoryImpl();
      final fcmDatasource = ref.watch(fcmDatasourceProvider);
      return AuthController(authRepository, profileRepository, fcmDatasource);
    });
