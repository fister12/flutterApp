class AppException implements Exception {
  final String message;
  final int? statusCode;
  final String? details;

  const AppException({
    required this.message,
    this.statusCode,
    this.details,
  });

  @override
  String toString() => 'AppException: $message (code: $statusCode)';
}

class NetworkException extends AppException {
  const NetworkException({String message = 'Network error occurred'})
      : super(message: message);
}

class ServerException extends AppException {
  const ServerException({
    String message = 'Server error occurred',
    int? statusCode,
  }) : super(message: message, statusCode: statusCode);
}

class CacheException extends AppException {
  const CacheException({String message = 'Cache error occurred'})
      : super(message: message);
}

class AuthException extends AppException {
  const AuthException({String message = 'Authentication failed'})
      : super(message: message);
}

class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  const ValidationException({
    String message = 'Validation failed',
    this.fieldErrors,
  }) : super(message: message);
}
