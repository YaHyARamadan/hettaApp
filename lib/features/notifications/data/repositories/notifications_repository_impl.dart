import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/domain/repositories/notifications_repository.dart';

final class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._dataSource);

  final NotificationsRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications({
    required String languageCode,
  }) => guardRequest(
    () => _dataSource.getNotifications(languageCode: languageCode),
  );
}
