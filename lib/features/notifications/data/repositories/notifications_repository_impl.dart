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

  @override
  Stream<AppNotification> watchNew({required String languageCode}) =>
      _dataSource.watchNew(languageCode: languageCode);

  @override
  Future<Either<Failure, Unit>> registerDevice(
    String token, {
    required String languageCode,
  }) => guardRequest(() async {
    await _dataSource.registerDevice(token, languageCode: languageCode);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> unregisterDevice(String token) =>
      guardRequest(() async {
        await _dataSource.unregisterDevice(token);
        return unit;
      });
}
