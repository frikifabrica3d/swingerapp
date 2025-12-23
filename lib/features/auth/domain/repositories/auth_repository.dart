import '../entities/auth_user.dart';

/// Result type for auth operations.
/// Either success with data or failure with error message.
sealed class AuthResult<T> {
  const AuthResult();
}

class AuthSuccess<T> extends AuthResult<T> {
  const AuthSuccess(this.data);
  final T data;
}

class AuthError<T> extends AuthResult<T> {
  const AuthError(this.message, [this.code]);
  final String message;
  final String? code;
}

/// Abstract repository for authentication operations.
/// Domain layer - no implementation details.
abstract class AuthRepository {
  /// Stream of auth state changes.
  Stream<AuthUser?> observeAuthState();

  /// Get current user (synchronous).
  AuthUser? get currentUser;

  /// Sign in with email and password.
  Future<AuthResult<AuthUser>> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Create new user with email and password.
  Future<AuthResult<AuthUser>> signUpWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Sign out the current user.
  Future<AuthResult<void>> signOut();
}
