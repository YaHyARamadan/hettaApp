import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/exceptions.dart';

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

/// The input was rejected before reaching the server.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// The message of the [UnauthorizedFailure] for a suspended or banned
/// account.
const String accountBlockedMessage = 'account suspended';

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

/// The device location could not be read; [problem] says why, so the screen
/// can offer the right fix (turn location on, allow it, open settings).
final class LocationFailure extends Failure {
  const LocationFailure(super.message, this.problem);

  final LocationProblem problem;

  @override
  List<Object?> get props => [message, problem];
}

/// Maps a data-layer exception to the matching failure.
extension AppExceptionX on AppException {
  Failure toFailure() => switch (this) {
    ServerException(:final code) => ServerFailure(message, code: code),
    NetworkException() => NetworkFailure(message),
    CacheException() => CacheFailure(message),
    UnauthorizedException() => UnauthorizedFailure(message),
    LocationException(:final problem) => LocationFailure(message, problem),
  };
}
