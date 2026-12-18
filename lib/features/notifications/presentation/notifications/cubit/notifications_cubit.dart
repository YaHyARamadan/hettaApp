import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/notifications/data/notifications_service.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';

/// ViewModel for the notifications page.
final class NotificationsCubit extends LoadCubit<List<AppNotification>> {
  NotificationsCubit({required this.languageCode});

  final NotificationsService _service = NotificationsService();
  final String languageCode;

  @override
  Future<List<AppNotification>> request() =>
      _service.getNotifications(languageCode: languageCode);
}
