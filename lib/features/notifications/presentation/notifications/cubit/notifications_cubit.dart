import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/domain/usecases/get_notifications_usecase.dart';

/// ViewModel for the notifications page.
final class NotificationsCubit extends LoadCubit<List<AppNotification>> {
  NotificationsCubit(this._getNotifications, {required this.languageCode});

  final GetNotificationsUseCase _getNotifications;
  final String languageCode;

  @override
  Future<Either<Failure, List<AppNotification>>> request() =>
      _getNotifications(languageCode: languageCode);
}
