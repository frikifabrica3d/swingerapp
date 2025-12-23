import 'package:firebase_auth/firebase_auth.dart' as firebase;

import '../../domain/entities/auth_user.dart';

/// Model class for Firebase User.
/// Maps between Firebase User and domain AuthUser.
class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.uid,
    required super.email,
    super.displayName,
    super.photoUrl,
    super.emailVerified,
  });

  /// Creates AuthUserModel from Firebase User.
  factory AuthUserModel.fromFirebaseUser(firebase.User user) {
    return AuthUserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified,
    );
  }

  /// Converts to domain entity.
  AuthUser toEntity() {
    return AuthUser(
      uid: uid,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      emailVerified: emailVerified,
    );
  }
}
