import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';

abstract interface class NotificationsRepository {
  /// The user's notifications, newest first.
  Future<Either<Failure, List<AppNotification>>> getNotifications({
    required String languageCode,
  });

  /// New notifications as they arrive, while the app runs.
  Stream<AppNotification> watchNew({required String languageCode});

  /// Sends this device's pushes to the signed-in user, in [languageCode].
  Future<Either<Failure, Unit>> registerDevice(
    String token, {
    required String languageCode,
  });

  /// This device gets no more pushes for the signed-in user.
  Future<Either<Failure, Unit>> unregisterDevice(String token);
}
