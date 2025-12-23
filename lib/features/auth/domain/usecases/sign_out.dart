import '../repositories/auth_repository.dart';

/// Use case for signing out.
class SignOut {
  const SignOut(this._repository);

  final AuthRepository _repository;

  /// Executes sign out.
  Future<AuthResult<void>> call() => _repository.signOut();
}
