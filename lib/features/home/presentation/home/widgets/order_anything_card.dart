import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// "Order anything from anywhere": opens the request composer.
class OrderAnythingCard extends StatelessWidget {
  const OrderAnythingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: AppSurfaceCard(
        color: AppColors.onSurface,
        onTap: () => context.pushNamed(RouteNames.newRequest),
        child: Row(
          children: [
            const Icon(
              Icons.shopping_bag_rounded,
              color: AppColors.primary,
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.requestTitle,
                    style: AppTextStyles.title.copyWith(
                      color: AppColors.onSecondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    l10n.requestCardHint,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onSecondary.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(AppIcons.arrowForward, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
