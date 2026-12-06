/// Typed application errors. Presentation maps these to friendly,
/// understandable messages — especially during offline usage.
sealed class AppException implements Exception {
  const AppException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkException extends AppException {
  const NetworkException([Object? cause])
      : super('No internet connection or host unreachable.', cause);
}

final class ServerException extends AppException {
  const ServerException(this.statusCode, [Object? cause])
      : super('Server error (HTTP $statusCode).', cause);

  final int statusCode;
}

final class CacheException extends AppException {
  const CacheException([Object? cause]) : super('Local data error.', cause);
}

final class ValidationException extends AppException {
  const ValidationException(String message) : super(message);
}
