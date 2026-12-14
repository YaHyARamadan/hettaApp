import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// "Problem with this order? Contact customer service": with an [orderId]
/// it opens that order's problem page (its number fixed), otherwise a new
/// report. Either reaches every customer service account.
class AppSupportLink extends StatelessWidget {
  const AppSupportLink({super.key, this.orderId});

  final String? orderId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => switch (orderId) {
        final String id => context.pushNamed(
          RouteNames.orderProblem,
          pathParameters: {'orderId': id},
        ),
        null => context.pushNamed(
          RouteNames.reports,
          queryParameters: {'new': '1'},
        ),
      },
      child: Row(
        children: [
          Icon(AppIcons.support, color: AppColors.onSurface, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.supportOrderProblem,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.supportContactDesk,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink500,
                  ),
                ),
              ],
            ),
          ),
          Icon(AppIcons.chevronForward, color: AppColors.onSurface),
        ],
      ),
    );
  }
}
