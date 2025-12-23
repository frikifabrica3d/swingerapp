import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Use case for signing up with email and password.
class SignUp {
  const SignUp(this._repository);

  final AuthRepository _repository;

  /// Executes sign up (create new account).
  Future<AuthResult<AuthUser>> call({
    required String email,
    required String password,
  }) {
    return _repository.signUpWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
}
