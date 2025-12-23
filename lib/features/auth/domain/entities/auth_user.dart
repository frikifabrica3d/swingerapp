/// Domain entity representing an authenticated user.
/// Pure Dart - no Flutter/Firebase dependencies.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.emailVerified = false,
  });

  /// Unique user identifier
  final String uid;

  /// User's email address
  final String email;

  /// User's display name (optional)
  final String? displayName;

  /// User's photo URL (optional)
  final String? photoUrl;

  /// Whether the email is verified
  final bool emailVerified;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthUser && runtimeType == other.runtimeType && uid == other.uid;

  @override
  int get hashCode => uid.hashCode;

  @override
  String toString() => 'AuthUser(uid: $uid, email: $email)';
}
