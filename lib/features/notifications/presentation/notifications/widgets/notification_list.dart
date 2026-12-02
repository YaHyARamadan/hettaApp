import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/presentation/notifications/widgets/notification_tile.dart';
import 'package:material_ui/material_ui.dart';

class NotificationList extends StatelessWidget {
  const NotificationList({super.key, required this.notifications});

  final List<AppNotification> notifications;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final AppNotification notification in notifications)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: NotificationTile(notification: notification),
        ),
    ],
  );
}
