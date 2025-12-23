import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Use case for signing in with email and password.
class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  /// Executes sign in.
  Future<AuthResult<AuthUser>> call({
    required String email,
    required String password,
  }) {
    return _repository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
}
