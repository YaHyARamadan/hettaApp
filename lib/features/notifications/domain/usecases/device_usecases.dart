import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/notifications/domain/repositories/notifications_repository.dart';

/// Sends pushes for the signed-in user to this device.
class RegisterDeviceUseCase {
  const RegisterDeviceUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<Either<Failure, Unit>> call(
    String token, {
    required String languageCode,
  }) {
    if (token.trim().isEmpty) {
      return Future.value(const Left(ValidationFailure('token')));
    }
    return _repository.registerDevice(token, languageCode: languageCode);
  }
}

/// Stops pushes for the signed-in user on this device (before signing out).
class UnregisterDeviceUseCase {
  const UnregisterDeviceUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<Either<Failure, Unit>> call(String token) =>
      _repository.unregisterDevice(token);
}
