import 'package:firebase_auth/firebase_auth.dart' as firebase;

import '../../../../core/errors/error_mapper.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

/// Implementation of AuthRepository using Firebase.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({FirebaseAuthDatasource? datasource})
    : _datasource = datasource ?? FirebaseAuthDatasource();

  final FirebaseAuthDatasource _datasource;

  @override
  Stream<AuthUser?> observeAuthState() => _datasource.authStateChanges;

  @override
  AuthUser? get currentUser => _datasource.currentUser;

  @override
  Future<AuthResult<AuthUser>> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _datasource.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return AuthSuccess(user);
    } on firebase.FirebaseAuthException catch (e) {
      final failure = ErrorMapper.mapFirebaseAuthException(e);
      return AuthError(failure.message, failure.code);
    } catch (e) {
      return AuthError(e.toString());
    }
  }

  @override
  Future<AuthResult<AuthUser>> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _datasource.signUpWithEmailAndPassword(
        email: email,
        password: password,
      );
      return AuthSuccess(user);
    } on firebase.FirebaseAuthException catch (e) {
      final failure = ErrorMapper.mapFirebaseAuthException(e);
      return AuthError(failure.message, failure.code);
    } catch (e) {
      return AuthError(e.toString());
    }
  }

  @override
  Future<AuthResult<void>> signOut() async {
    try {
      await _datasource.signOut();
      return const AuthSuccess(null);
    } catch (e) {
      return AuthError(e.toString());
    }
  }
}
