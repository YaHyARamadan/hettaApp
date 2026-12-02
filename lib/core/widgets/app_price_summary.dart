import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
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
        _SummaryRow(
          label: l10n.cartSubtotal,
          value: Formatters.formatPiasters(subtotalInPiasters, lang),
        ),
        _SummaryRow(
          label: l10n.cartDeliveryFee,
          value: deliveryFeeInPiasters == 0
              ? l10n.commonFree
              : Formatters.formatPiasters(deliveryFeeInPiasters, lang),
        ),
        if (discountInPiasters > 0)
          _SummaryRow(
            label: l10n.cartDiscount,
            value: '− ${Formatters.formatPiasters(discountInPiasters, lang)}',
          ),
        const Divider(height: 16),
        _SummaryRow(
          label: l10n.cartTotal,
          value: Formatters.formatPiasters(totalInPiasters, lang),
          emphasized: true,
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final TextStyle style =
        (emphasized ? AppTextStyles.title : AppTextStyles.body).copyWith(
          fontWeight: emphasized ? FontWeight.w700 : FontWeight.w400,
          color: AppColors.onSurface.withValues(alpha: emphasized ? 1 : 0.8),
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
