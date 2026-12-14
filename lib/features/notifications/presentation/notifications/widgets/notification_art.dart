import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_illustrations.dart';
import 'package:hetta/core/widgets/app_glossy_badge.dart';
import 'package:hetta/features/notifications/domain/entities/app_notification.dart';
import 'package:material_ui/material_ui.dart';

const String _rider = 'assets/images/delivery_mann.png';
const String _burger = 'assets/images/products/burger.png';

/// The picture at the start of a notification: the rider on his scooter,
/// the HETTA box, a burger, or a shiny badge for offers, rewards and
/// maintenance.
class NotificationArt extends StatelessWidget {
  const NotificationArt({super.key, required this.type, this.size = 76});

  final NotificationType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Widget art = switch (type) {
      NotificationType.order => _picture(_rider),
      NotificationType.welcome => _picture(AppIllustrations.emptyBox),
      NotificationType.restaurant => _picture(_burger),
      NotificationType.offer => AppGlossyBadge(
        color: AppColors.primary,
        label: '%',
        foreground: AppColors.onSurface,
        size: size * 0.8,
      ),
      NotificationType.reward => AppGlossyBadge(
        color: AppColors.primary,
        icon: AppIcons.gift,
        foreground: AppColors.onSurface,
        size: size * 0.8,
      ),
      NotificationType.rate => AppGlossyBadge(
        color: AppColors.primary,
        icon: AppIcons.star,
        foreground: AppColors.onSurface,
        size: size * 0.8,
      ),
      NotificationType.support => AppGlossyBadge(
        color: AppColors.onSurface,
        icon: AppIcons.support,
        size: size * 0.8,
      ),
      NotificationType.partner || NotificationType.review => AppGlossyBadge(
        color: AppColors.primary,
        icon: AppIcons.partner,
        foreground: AppColors.onSurface,
        size: size * 0.8,
      ),
      NotificationType.wallet => AppGlossyBadge(
        color: AppColors.onSurface,
        icon: AppIcons.wallet,
        size: size * 0.8,
      ),
      NotificationType.maintenance => AppGlossyBadge(
        color: AppColors.primary,
        icon: AppIcons.notification,
        foreground: AppColors.onSurface,
        size: size * 0.8,
      ),
    };
    return SizedBox.square(
      dimension: size,
      child: Center(child: art),
    );
  }

  Widget _picture(String asset) => Image.asset(
    asset,
    width: size,
    height: size,
    fit: BoxFit.contain,
    cacheWidth: (size * 3).round(),
    excludeFromSemantics: true,
  );
}
