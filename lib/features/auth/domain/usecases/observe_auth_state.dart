import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Use case for observing authentication state changes.
class ObserveAuthState {
  const ObserveAuthState(this._repository);

  final AuthRepository _repository;

  /// Returns a stream of auth state changes.
  /// Emits null when user is signed out.
  Stream<AuthUser?> call() => _repository.observeAuthState();
}
