import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/features/rider/presentation/shared/rider_order_text.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_route_stop.dart';
import 'package:material_ui/material_ui.dart';

/// From where to where: the shop or pickup, a dotted line with the road
/// distance, then the customer's address.
class RiderOrderRoute extends StatelessWidget {
  const RiderOrderRoute({super.key, required this.order});

  final StaffOrder order;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final String from = RiderOrderText.from(l10n, order, lang);
    final double? km = order.distanceKm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RiderRouteStop(icon: AppIcons.storefront, text: from),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 9),
          child: Row(
            children: [
              Container(width: 2, height: 22, color: AppColors.line),
              const SizedBox(width: 16),
              if (km != null)
                Text(
                  l10n.checkoutDistance(km.toStringAsFixed(1)),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink500,
                  ),
                ),
            ],
          ),
        ),
        RiderRouteStop(
          icon: AppIcons.location,
          text: order.addressText.isEmpty ? '—' : order.addressText,
        ),
      ],
    );
  }
}
