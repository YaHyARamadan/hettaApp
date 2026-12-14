import 'package:hetta/core/widgets/app_stagger_in.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/presentation/notifications/widgets/notification_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The notifications, newest first, sliding in one after another.
class NotificationList extends StatelessWidget {
  const NotificationList({super.key, required this.notifications});

  final List<AppNotification> notifications;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (int index, AppNotification notification)
          in notifications.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppStaggerIn(
            index: index,
            child: NotificationTile(notification: notification),
          ),
        ),
    ],
  );
}
