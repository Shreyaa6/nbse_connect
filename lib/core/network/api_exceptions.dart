/// Base class for all custom application exceptions.
class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, [this.statusCode]);

  @override
  String toString() => 'AppException(statusCode: $statusCode, message: $message)';
}

/// Thrown when there is no network connectivity.
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No Internet connection. Please verify your network.',
  ]);
}

/// Thrown when the server responds with a 5xx error.
class ServerException extends AppException {
  const ServerException([
    super.message = 'Internal server error. Please try again later.',
    super.statusCode,
  ]);
}

/// Thrown when authentication fails or token is expired (401/403).
class UnauthorizedException extends AppException {
  const UnauthorizedException([
    String message = 'Session expired. Please log in again.',
  ]) : super(message, 401);
}

/// Thrown when the requested resource is not found (404).
class NotFoundException extends AppException {
  const NotFoundException([
    String message = 'The requested resource was not found.',
  ]) : super(message, 404);
}
