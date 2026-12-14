import 'package:go_router/go_router.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/time_ago.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:hetta/features/notifications/presentation/notifications/widgets/notification_art.dart';
import 'package:material_ui/material_ui.dart';

/// A notification: its picture, title, text, how long ago it came, and a
/// chevron to where it leads (offers, orders, restaurants).
class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification});

  final AppNotification notification;

  void _open(BuildContext context) {
    final String? orderId = notification.orderId;
    switch (notification.type) {
      // Order pages live in the orders tab: going there (not pushing over
      // this page) shows them in front, with the tab bar.
      case NotificationType.rate when orderId != null:
        context.goNamed(
          RouteNames.orderDetails,
          pathParameters: {'orderId': orderId},
          queryParameters: {'rate': '1'},
        );
      case NotificationType.order when orderId != null:
        context.goNamed(
          RouteNames.orderDetails,
          pathParameters: {'orderId': orderId},
        );
      case NotificationType.support:
        context.pushNamed(RouteNames.reports);
      case NotificationType.partner:
        context.pushNamed(RouteNames.partner);
      case NotificationType.review:
        context.pushNamed(RouteNames.admin);
      case NotificationType.wallet:
        final String role = getIt<AuthSession>().role;
        if (role == 'admin' || role == 'manager') {
          context.pushNamed(RouteNames.admin);
        } else if (role == 'rider') {
          context.goNamed(RouteNames.riderWallet);
        } else {
          context.goNamed(RouteNames.profile);
        }
      case NotificationType.offer || NotificationType.reward:
        context.pushNamed(RouteNames.offers);
      case NotificationType.order || NotificationType.rate:
        context.goNamed(RouteNames.orders);
      case NotificationType.restaurant:
        context.goNamed(RouteNames.categories);
      case NotificationType.welcome || NotificationType.maintenance:
        context.goNamed(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    padding: const EdgeInsetsDirectional.fromSTEB(8, 12, 12, 12),
    borderRadius: 24,
    onTap: () => _open(context),
    child: Row(
      children: [
        NotificationArt(type: notification.type),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                notification.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink700),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              timeAgo(AppLocalizations.of(context), notification.createdAt),
              style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
            ),
            const SizedBox(height: 16),
            Icon(AppIcons.chevronForward, color: AppColors.onSurface, size: 24),
          ],
        ),
      ],
    ),
  );
}
