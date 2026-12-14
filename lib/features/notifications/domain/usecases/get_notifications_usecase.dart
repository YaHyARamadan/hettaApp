import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/domain/repositories/notifications_repository.dart';

class GetNotificationsUseCase {
  const GetNotificationsUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<Either<Failure, List<AppNotification>>> call({
    required String languageCode,
  }) => _repository.getNotifications(languageCode: languageCode);
}

/// New notifications as they arrive, for live alerts.
class WatchNotificationsUseCase {
  const WatchNotificationsUseCase(this._repository);

  final NotificationsRepository _repository;

  Stream<AppNotification> call({required String languageCode}) =>
      _repository.watchNew(languageCode: languageCode);
}
