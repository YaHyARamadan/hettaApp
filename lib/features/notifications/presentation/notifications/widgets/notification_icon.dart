import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:material_ui/material_ui.dart';

/// The round icon for a notification type.
class NotificationIcon extends StatelessWidget {
  const NotificationIcon({super.key, required this.type});

  final NotificationType type;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color background) = switch (type) {
      NotificationType.offer => (AppIcons.offer, AppColors.accent),
      NotificationType.order => (AppIcons.delivery, AppColors.primary),
      NotificationType.reward => (AppIcons.gift, AppColors.error),
      NotificationType.welcome => (AppIcons.favoriteFilled, AppColors.primary),
      NotificationType.restaurant => (AppIcons.storefront, AppColors.primary),
      NotificationType.maintenance => (
        AppIcons.notification,
        AppColors.primary,
      ),
    };
    final Color iconColor =
        background == AppColors.accent || background == AppColors.error
        ? AppColors.onSecondary
        : AppColors.onSurface;
    return AppIconCircle(
      icon: icon,
      size: 48,
      backgroundColor: background,
      iconColor: iconColor,
    );
  }
}
