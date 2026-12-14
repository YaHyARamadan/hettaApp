import 'package:hetta/core/theme/app_radii.dart';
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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: AppSurfaceCard(
        color: AppColors.primary,
        onTap: () => context.pushNamed(RouteNames.newRequest),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.inkSolid,
                borderRadius: AppRadii.cardAll,
              ),
              child: const Icon(
                AppIcons.bag,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.requestTitle,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 15,
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.requestCardHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onPrimary.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              AppIcons.arrowForward,
              size: 20,
              color: AppColors.onPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
