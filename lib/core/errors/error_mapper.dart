import 'package:firebase_auth/firebase_auth.dart';

import 'failure.dart';

/// Maps Firebase exceptions to domain Failures.
class ErrorMapper {
  ErrorMapper._();

  /// Maps FirebaseAuthException to AuthFailure.
  static AuthFailure mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return AuthFailure.userNotFound;
      case 'wrong-password':
        return AuthFailure.wrongPassword;
      case 'email-already-in-use':
        return AuthFailure.emailAlreadyInUse;
      case 'invalid-email':
        return AuthFailure.invalidEmail;
      case 'weak-password':
        return AuthFailure.weakPassword;
      case 'user-disabled':
        return AuthFailure.userDisabled;
      case 'too-many-requests':
        return AuthFailure.tooManyRequests;
      case 'network-request-failed':
        return AuthFailure.networkError;
      case 'invalid-credential':
        return const AuthFailure(
          'Invalid email or password.',
          'invalid-credential',
        );
      default:
        return AuthFailure(e.message ?? 'Authentication failed.', e.code);
    }
  }

  /// Maps any exception to a Failure.
  static Failure mapException(Object e) {
    if (e is FirebaseAuthException) {
      return mapFirebaseAuthException(e);
    }
    if (e is FirebaseException) {
      return ServerFailure(e.message ?? 'Firebase error occurred.', e.code);
    }
    return ServerFailure(e.toString());
  }
}
