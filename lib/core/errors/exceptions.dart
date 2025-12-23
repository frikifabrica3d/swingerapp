class ServerException implements Exception {
  final String message;
  final String? code;

  const ServerException({required this.message, this.code});

  @override
  String toString() => 'ServerException: $message';
}

class CacheException implements Exception {
  final String message;
  const CacheException({required this.message});

  @override
  String toString() => 'CacheException: $message';
}

class AuthException implements Exception {
  final String message;
  final String? code;
  const AuthException({required this.message, this.code});

  @override
  String toString() => 'AuthException: $message';
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'Error de conexión. Verifica tu red']);

  @override
  String toString() => 'NetworkException: $message';
}

class UnknownException implements Exception {
  final String message;
  const UnknownException([this.message = 'Error inesperado']);

  @override
  String toString() => 'UnknownException: $message';
}
