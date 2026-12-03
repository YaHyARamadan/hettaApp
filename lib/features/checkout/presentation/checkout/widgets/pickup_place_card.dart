import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';
import 'package:material_ui/material_ui.dart';

/// Optional: a shop on the map the rider should buy the order from.
class PickupPlaceCard extends StatelessWidget {
  const PickupPlaceCard({
    super.key,
    required this.pickup,
    required this.onChanged,
  });

  final PickupPoint? pickup;
  final ValueChanged<PickupPoint?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final PickupPoint? picked = await context.pushNamed<PickupPoint>(
      RouteNames.pickPlace,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PickupPoint? chosen = pickup;
    return AppSurfaceCard(
      borderRadius: 20,
      onTap: () => _pick(context),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
      child: Row(
        children: [
          const Icon(AppIcons.storefront, color: AppColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.checkoutBuyFrom,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  chosen == null ? l10n.checkoutBuyFromHint : chosen.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          if (chosen != null)
            IconButton(
              tooltip: l10n.checkoutBuyFromClear,
              onPressed: () => onChanged(null),
              icon: const Icon(AppIcons.close),
            )
          else
            const Icon(AppIcons.chevronForward),
        ],
      ),
    );
  }
}
