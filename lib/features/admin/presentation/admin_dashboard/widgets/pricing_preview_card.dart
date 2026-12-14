import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/admin/domain/entities/delivery_pricing.dart';
import 'package:material_ui/material_ui.dart';

/// What a 3, 5 and 10 km delivery means for everyone with the pricing on
/// screen: the customer pays, the rider gets, the app fee, the company keeps.
class PricingPreviewCard extends StatelessWidget {
  const PricingPreviewCard({super.key, required this.pricing});

  final DeliveryPricing? pricing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final DeliveryPricing? p = pricing;
    String money(int value) => Formatters.formatPiasters(value, lang);
    final TextStyle head = AppTextStyles.caption.copyWith(
      color: AppColors.ink500,
      fontWeight: FontWeight.w600,
    );
    const TextStyle cell = TextStyle(
      fontFeatures: [FontFeature.tabularFigures()],
    );
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: p == null || !p.isValid
          ? Text(l10n.riderPaymentInvalid, style: AppTextStyles.caption)
          : Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  children: [
                    Text(l10n.adminPricingDistance, style: head),
                    Text(l10n.adminPricingCustomerPays, style: head),
                    Text(l10n.adminPricingRiderGets, style: head),
                    Text(l10n.adminPricingCompanyKeeps, style: head),
                  ],
                ),
                for (final double km in const [3, 5, 10])
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(l10n.checkoutDistance('${km.toInt()}')),
                      ),
                      Text(money(p.customerFeeFor(km)), style: cell),
                      Text(money(p.riderNetOf(p.feeFor(km))), style: cell),
                      Text(money(p.companyMarginFor(km)), style: cell),
                    ],
                  ),
              ],
            ),
    );
  }
}
