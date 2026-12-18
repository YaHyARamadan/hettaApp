import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// Why the device location could not be read.
enum LocationProblem { serviceDisabled, denied, deniedForever, unavailable }

/// The error type used across the app. Implements [Exception] so services can
/// throw it directly and Cubits catch it.
sealed class Failure extends Equatable implements Exception {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() => '$runtimeType: $message';
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.code});

  final int? code;

  @override
  List<Object?> get props => [message, code];
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

const String accountBlockedMessage = 'account suspended';

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

final class LocationFailure extends Failure {
  const LocationFailure(super.message, this.problem);

  final LocationProblem problem;

  @override
  List<Object?> get props => [message, problem];
}

/// Converts any thrown error into a [Failure] for UI error views.
Failure toFailure(Object error) {
  if (error is Failure) return error;
  if (error is FormatException) return ServerFailure(error.message);
  debugPrint('Error: $error');
  return const ServerFailure('Unexpected error.');
}
