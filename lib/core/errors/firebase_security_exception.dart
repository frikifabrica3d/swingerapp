/// Firebase Security Exceptions
/// Specific exceptions for Firebase security errors (App Check, Permissions, etc.)
class FirebaseSecurityException implements Exception {
  const FirebaseSecurityException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'FirebaseSecurityException($code): $message';
}

/// Permission Denied - User lacks Firestore permissions
class PermissionDeniedException extends FirebaseSecurityException {
  const PermissionDeniedException([String? message])
    : super(
        'permission-denied',
        message ?? 'No tienes permiso para realizar esta acción',
      );
}

/// Failed Precondition - Usually App Check or validation failure
class FailedPreconditionException extends FirebaseSecurityException {
  const FailedPreconditionException([String? message])
    : super(
        'failed-precondition',
        message ?? 'Por favor actualiza la aplicación',
      );
}

/// Unauthenticated - User not signed in
class UnauthenticatedException extends FirebaseSecurityException {
  const UnauthenticatedException([String? message])
    : super(
        'unauthenticated',
        message ?? 'Debes iniciar sesión para continuar',
      );
}

/// Not Found - Document doesn't exist
class NotFoundException extends FirebaseSecurityException {
  const NotFoundException([String? message])
    : super('not-found', message ?? 'El contenido solicitado no existe');
}

/// Resource Exhausted - Rate limit exceeded
class ResourceExhaustedException extends FirebaseSecurityException {
  const ResourceExhaustedException([String? message])
    : super(
        'resource-exhausted',
        message ?? 'Demasiadas solicitudes. Intenta más tarde',
      );
}

/// Aborted - Transaction conflict
class AbortedException extends FirebaseSecurityException {
  const AbortedException([String? message])
    : super('aborted', message ?? 'Operación cancelada. Intenta nuevamente');
}

/// Already Exists - Duplicate resource
class AlreadyExistsException extends FirebaseSecurityException {
  const AlreadyExistsException([String? message])
    : super('already-exists', message ?? 'Este recurso ya existe');
}

/// Invalid Argument - Bad input
class InvalidArgumentException extends FirebaseSecurityException {
  const InvalidArgumentException([String? message])
    : super(
        'invalid-argument',
        message ?? 'Los datos proporcionados son inválidos',
      );
}

/// Data Loss - Unrecoverable error
class DataLossException extends FirebaseSecurityException {
  const DataLossException([String? message])
    : super(
        'data-loss',
        message ?? 'Ocurrió un error inesperado. Contacta soporte',
      );
}

/// Unavailable - Service temporarily down
class UnavailableException extends FirebaseSecurityException {
  const UnavailableException([String? message])
    : super(
        'unavailable',
        message ?? 'Servicio temporalmente no disponible. Intenta más tarde',
      );
}
