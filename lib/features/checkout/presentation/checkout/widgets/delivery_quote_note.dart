import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:material_ui/material_ui.dart';

/// How the delivery was priced: the road distance and any delivery offer.
class DeliveryQuoteNote extends StatelessWidget {
  const DeliveryQuoteNote({super.key, required this.quote});

  final DeliveryQuote quote;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double? km = quote.distanceKm;
    final int adjust = quote.adjustPercent;
    final String lang = Localizations.localeOf(context).languageCode;
    final List<String> parts = [
      if (km != null) l10n.checkoutDistance(km.toStringAsFixed(1)),
      if (adjust < 0 && !quote.isFree) l10n.checkoutDeliveryOffer('${-adjust}'),
      if (quote.isFree) l10n.checkoutDeliveryFree,
    ];
    if (parts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(
            AppIcons.delivery,
            size: 16,
            color: adjust < 0 || quote.isFree
                ? AppColors.success
                : AppColors.ink500,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              parts.join(lang == 'ar' ? ' · ' : ' · '),
              style: AppTextStyles.caption.copyWith(color: AppColors.ink700),
            ),
          ),
        ],
      ),
    );
  }
}
