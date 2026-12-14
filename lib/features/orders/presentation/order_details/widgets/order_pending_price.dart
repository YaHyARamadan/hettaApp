import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_summary_row.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:material_ui/material_ui.dart';

/// A private order before the rider buys it: the delivery is known, the
/// items come at the receipt's price.
class OrderPendingPrice extends StatelessWidget {
  const OrderPendingPrice({super.key, required this.details});

  final OrderDetails details;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSummaryRow(
          label: l10n.cartSubtotal,
          value: l10n.orderItemsAfterPurchase,
        ),
        AppSummaryRow(
          label: l10n.cartDeliveryFee,
          value: details.deliveryFeeInPiasters == 0
              ? l10n.commonFree
              : Formatters.formatPiasters(details.deliveryFeeInPiasters, lang),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.requestItemsLater,
          style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
        ),
      ],
    );
  }
}
