import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/time_ago.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/presentation/notifications/widgets/notification_icon.dart';
import 'package:material_ui/material_ui.dart';

/// A notification: its icon, title, text and how long ago it came.
class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    padding: const EdgeInsets.all(12),
    borderRadius: 20,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NotificationIcon(type: notification.type),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.title,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                notification.body,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.onSurface.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          timeAgo(AppLocalizations.of(context), notification.createdAt),
          style: AppTextStyles.caption.copyWith(
            color: AppColors.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    ),
  );
}
