import 'package:firebase_core/firebase_core.dart';
import 'firebase_security_exception.dart';
import 'exceptions.dart';

/// Maps Firebase exceptions to domain-specific exceptions
/// Handles security errors with user-friendly messages
class FirebaseErrorMapper {
  /// Maps FirebaseException to application-specific exception
  static Exception mapFirebaseException(FirebaseException exception) {
    // Log the raw error for debugging (in production, send to Crashlytics)
    print(
      '[Firebase Error] Code: ${exception.code}, Message: ${exception.message}',
    );

    switch (exception.code) {
      // ========== SECURITY ERRORS ==========

      case 'permission-denied':
        return _handlePermissionDenied(exception);

      case 'failed-precondition':
        return _handleFailedPrecondition(exception);

      case 'unauthenticated':
        return const UnauthenticatedException(
          'Tu sesión ha expirado. Por favor inicia sesión nuevamente',
        );

      // ========== DATA ERRORS ==========

      case 'not-found':
        return const NotFoundException(
          'El contenido que buscas no existe o fue eliminado',
        );

      case 'already-exists':
        return const AlreadyExistsException(
          'Este recurso ya existe. No puedes crearlo de nuevo',
        );

      case 'invalid-argument':
        return InvalidArgumentException(
          exception.message ?? 'Los datos proporcionados son inválidos',
        );

      // ========== OPERATIONAL ERRORS ==========

      case 'resource-exhausted':
        return const ResourceExhaustedException(
          'Has realizado demasiadas acciones. Espera un momento e intenta de nuevo',
        );

      case 'aborted':
        return const AbortedException(
          'La operación fue cancelada. Por favor intenta nuevamente',
        );

      case 'unavailable':
        return const UnavailableException(
          'El servicio no está disponible en este momento. Verifica tu conexión e intenta más tarde',
        );

      case 'deadline-exceeded':
        return const UnavailableException(
          'La operación tardó demasiado. Verifica tu conexión e intenta de nuevo',
        );

      case 'data-loss':
        return const DataLossException(
          'Ocurrió un error grave. Por favor contacta a soporte',
        );

      // ========== UNKNOWN ==========

      default:
        return UnknownException(
          'Ocurrió un error inesperado: ${exception.message ?? exception.code}',
        );
    }
  }

  /// Detailed handling for permission-denied errors
  /// Provides context-specific messages based on the error message
  static Exception _handlePermissionDenied(FirebaseException exception) {
    final message = exception.message?.toLowerCase() ?? '';

    // App Check failure (usually FAILED_PRECONDITION but can be PERMISSION_DENIED)
    if (message.contains('app check') || message.contains('attestation')) {
      return const FailedPreconditionException(
        'Verificación de seguridad fallida. Por favor actualiza la app o reinicia',
      );
    }

    // Missing authentication
    if (message.contains('missing or insufficient permissions')) {
      return const PermissionDeniedException(
        'No tienes permiso para acceder a este contenido. Asegúrate de haber completado tu perfil',
      );
    }

    // Onboarding incomplete
    if (message.contains('onboarding') || message.contains('profile')) {
      return const PermissionDeniedException(
        'Completa tu perfil antes de continuar',
      );
    }

    // Blocked user
    if (message.contains('block')) {
      return const PermissionDeniedException(
        'No puedes acceder a este contenido',
      );
    }

    // Generic permission denied
    return PermissionDeniedException(
      exception.message ?? 'No tienes permiso para realizar esta acción',
    );
  }

  /// Detailed handling for failed-precondition errors
  /// Usually App Check or validation failures
  static Exception _handleFailedPrecondition(FirebaseException exception) {
    final message = exception.message?.toLowerCase() ?? '';

    // App Check token invalid/expired
    if (message.contains('app check') ||
        message.contains('attestation') ||
        message.contains('token')) {
      return const FailedPreconditionException(
        'Verificación de seguridad fallida. Por favor reinicia la aplicación. Si el problema persiste, actualiza a la última versión',
      );
    }

    // Validation failure
    if (message.contains('validation') || message.contains('invalid')) {
      return InvalidArgumentException(
        exception.message ?? 'Los datos no cumplen con los requisitos',
      );
    }

    // Generic precondition failure
    return FailedPreconditionException(
      exception.message ?? 'No se cumplen las condiciones para esta operación',
    );
  }

  /// Maps generic exceptions to friendly messages
  static String getFriendlyErrorMessage(dynamic error) {
    if (error is FirebaseSecurityException) {
      return error.message;
    }

    if (error is FirebaseException) {
      final mapped = mapFirebaseException(error);
      if (mapped is FirebaseSecurityException) {
        return mapped.message;
      }
    }

    if (error is NetworkException) {
      return error.toString();
    }

    // Fallback
    return 'Ocurrió un error inesperado. Por favor intenta de nuevo';
  }
}
