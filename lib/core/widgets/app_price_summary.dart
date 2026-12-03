import 'package:hetta/core/widgets/app_summary_row.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:material_ui/material_ui.dart';

/// Subtotal, delivery fee, an optional discount and the total, used by the
/// cart, checkout and order details.
class AppPriceSummary extends StatelessWidget {
  const AppPriceSummary({
    super.key,
    required this.subtotalInPiasters,
    required this.deliveryFeeInPiasters,
    required this.totalInPiasters,
    this.discountInPiasters = 0,
  });

  final int subtotalInPiasters;
  final int deliveryFeeInPiasters;
  final int discountInPiasters;
  final int totalInPiasters;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return Column(
      children: [
        AppSummaryRow(
          label: l10n.cartSubtotal,
          value: Formatters.formatPiasters(subtotalInPiasters, lang),
        ),
        AppSummaryRow(
          label: l10n.cartDeliveryFee,
          value: deliveryFeeInPiasters == 0
              ? l10n.commonFree
              : Formatters.formatPiasters(deliveryFeeInPiasters, lang),
        ),
        if (discountInPiasters > 0)
          AppSummaryRow(
            label: l10n.cartDiscount,
            value: '− ${Formatters.formatPiasters(discountInPiasters, lang)}',
          ),
        const Divider(height: 16),
        AppSummaryRow(
          label: l10n.cartTotal,
          value: Formatters.formatPiasters(totalInPiasters, lang),
          emphasized: true,
        ),
      ],
    );
  }
}
