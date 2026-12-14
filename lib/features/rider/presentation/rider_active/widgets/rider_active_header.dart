import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/rider/presentation/rider_active/widgets/rider_active_order_builder.dart';
import 'package:hetta/features/rider/presentation/rider_active/widgets/rider_purchase_line.dart';
import 'package:hetta/features/rider/presentation/shared/rider_action_runner.dart';
import 'package:hetta/features/rider/presentation/shared/rider_order_text.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_step_strip.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/presentation/widgets/work_customer_line.dart';
import 'package:hetta/shared/presentation/widgets/work_kind_badge.dart';
import 'package:material_ui/material_ui.dart';

/// The top of the rider's order chat: what and for whom, a call button,
/// directions to where they head next (the shop, then the customer) and
/// the steps so far.
class RiderActiveHeader extends StatelessWidget {
  const RiderActiveHeader({super.key, required this.orderId});

  final String orderId;

  /// Before picking up, the rider heads to the shop; after, to the door.
  static bool headsToShop(StaffOrder order) =>
      order.riderStep.index < RiderStep.pickedUp.index;

  Future<void> _directions(BuildContext context, StaffOrder order) {
    final bool toShop = headsToShop(order);
    final GeoPoint? point = toShop ? order.pickupPoint : order.dropPoint;
    return RiderActionRunner.open(
      context,
      ExternalLinks.directions(
        latitude: point?.latitude,
        longitude: point?.longitude,
        address: toShop ? order.pickupLabel : order.addressText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return RiderActiveOrderBuilder(
      orderId: orderId,
      builder: (context, order) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: AppSurfaceCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  WorkKindBadge(
                    kind: order.kind,
                    imageUrl: order.storeImageUrl,
                    size: 40,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          RiderOrderText.title(l10n, order, lang),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        WorkCustomerLine(
                          name: order.customerName,
                          rating: order.customerRating,
                          ratings: order.customerRatings,
                        ),
                      ],
                    ),
                  ),
                  if (order.customerPhone.isNotEmpty)
                    IconButton(
                      tooltip: l10n.riderCallCustomer,
                      onPressed: () => RiderActionRunner.open(
                        context,
                        ExternalLinks.call(order.customerPhone),
                      ),
                      icon: const Icon(AppIcons.phone),
                    ),
                  if (order.status.isActive)
                    IconButton.filled(
                      tooltip: headsToShop(order)
                          ? l10n.riderDirectionsToShop
                          : l10n.riderDirections,
                      onPressed: () => _directions(context, order),
                      icon: const Icon(AppIcons.route),
                    ),
                ],
              ),
              if (order.purchaseInPiasters case final int bought) ...[
                const SizedBox(height: 8),
                RiderPurchaseLine(order: order, purchaseInPiasters: bought),
              ],
              if (order.status.isActive) ...[
                const SizedBox(height: 10),
                RiderStepStrip(step: order.riderStep),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
