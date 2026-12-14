import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/rider/presentation/shared/rider_order_text.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/presentation/widgets/work_customer_line.dart';
import 'package:hetta/shared/presentation/widgets/work_fact_chip.dart';
import 'package:hetta/shared/presentation/widgets/work_kind_badge.dart';
import 'package:material_ui/material_ui.dart';

/// The order's kind and store, the customer with their rating, and how
/// far the pickup and the delivery are.
class RiderOrderHead extends StatelessWidget {
  const RiderOrderHead({super.key, required this.order, this.kmToPickup});

  final StaffOrder order;
  final double? kmToPickup;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final double? toPickup = kmToPickup;
    final double? delivery = order.distanceKm;
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              WorkKindBadge(
                kind: order.kind,
                imageUrl: order.storeImageUrl,
                size: 52,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      RiderOrderText.title(l10n, order, lang),
                      style: AppTextStyles.title.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      RiderOrderText.kind(l10n, order.kind),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          WorkCustomerLine(
            name: order.customerName,
            rating: order.customerRating,
            ratings: order.customerRatings,
          ),
          if (toPickup != null || delivery != null) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (toPickup != null)
                  WorkFactChip(
                    icon: AppIcons.myLocation,
                    text: l10n.workKmToPickup(toPickup.toStringAsFixed(1)),
                  ),
                if (delivery != null)
                  WorkFactChip(
                    icon: AppIcons.route,
                    text: l10n.workKmDelivery(delivery.toStringAsFixed(1)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
