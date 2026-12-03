/// Base class for the exceptions thrown by data sources. Repositories catch
/// them and turn them into a failure for the layers above.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class ServerException extends AppException {
  const ServerException(super.message, {this.code});

  /// HTTP status code, when the server answered with an error.
  final int? code;
}

final class NetworkException extends AppException {
  const NetworkException(super.message);
}

final class CacheException extends AppException {
  const CacheException(super.message);
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException(super.message);
}

/// Why the device location could not be read.
enum LocationProblem { serviceDisabled, denied, deniedForever, unavailable }

final class LocationException extends AppException {
  const LocationException(super.message, this.problem);

  final LocationProblem problem;
}
