import 'package:equatable/equatable.dart';
import 'package:hatta/core/errors/exceptions.dart';

/// The error type the domain and presentation layers work with. It extends
/// [Equatable] so Cubit states that hold a failure compare by value.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.code});

  /// HTTP status code, when the server answered with an error.
  final int? code;

  @override
  List<Object?> get props => [message, code];
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

final class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

/// Maps a data-layer exception to the matching failure.
extension AppExceptionX on AppException {
  Failure toFailure() => switch (this) {
    ServerException(:final code) => ServerFailure(message, code: code),
    NetworkException() => NetworkFailure(message),
    CacheException() => CacheFailure(message),
    UnauthorizedException() => UnauthorizedFailure(message),
  };
}
