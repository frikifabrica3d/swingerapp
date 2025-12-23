import 'package:firebase_auth/firebase_auth.dart' as firebase;

import '../../domain/entities/auth_user.dart';
import '../models/auth_user_model.dart';

/// Mapper for auth-related data transformations.
class AuthMapper {
  AuthMapper._();

  /// Maps Firebase User to domain AuthUser.
  static AuthUser? fromFirebaseUser(firebase.User? user) {
    if (user == null) return null;
    return AuthUserModel.fromFirebaseUser(user).toEntity();
  }
}
