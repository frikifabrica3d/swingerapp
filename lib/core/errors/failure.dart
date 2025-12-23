/// Represents a failure in the application.
/// Domain layer error abstraction - no Flutter/Firebase imports.
sealed class Failure {
  const Failure(this.message, [this.code]);

  final String message;
  final String? code;

  @override
  String toString() => 'Failure($code): $message';
}

/// Authentication related failures.
class AuthFailure extends Failure {
  const AuthFailure(super.message, [super.code]);

  /// User not found
  static const userNotFound = AuthFailure(
    'No user found with this email.',
    'user-not-found',
  );

  /// Wrong password
  static const wrongPassword = AuthFailure(
    'Wrong password provided.',
    'wrong-password',
  );

  /// Email already in use
  static const emailAlreadyInUse = AuthFailure(
    'An account already exists with this email.',
    'email-already-in-use',
  );

  /// Invalid email format
  static const invalidEmail = AuthFailure(
    'The email address is not valid.',
    'invalid-email',
  );

  /// Weak password
  static const weakPassword = AuthFailure(
    'The password is too weak.',
    'weak-password',
  );

  /// User disabled
  static const userDisabled = AuthFailure(
    'This user account has been disabled.',
    'user-disabled',
  );

  /// Too many requests
  static const tooManyRequests = AuthFailure(
    'Too many attempts. Please try again later.',
    'too-many-requests',
  );

  /// Network error
  static const networkError = AuthFailure(
    'Network error. Please check your connection.',
    'network-request-failed',
  );

  /// Unknown error
  static const unknown = AuthFailure(
    'An unexpected error occurred.',
    'unknown',
  );
}

/// Server/Network related failures.
class ServerFailure extends Failure {
  const ServerFailure(super.message, [super.code]);
}

/// Cache/Local storage failures.
class CacheFailure extends Failure {
  const CacheFailure(super.message, [super.code]);
}
