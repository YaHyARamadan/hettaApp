import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/requests/presentation/open_requests/widgets/offer_total_line.dart';
import 'package:material_ui/material_ui.dart';

/// What the customer will see: items, the company's delivery for the
/// distance, the rider's raise and the total.
class OfferTotalPreview extends StatelessWidget {
  const OfferTotalPreview({
    super.key,
    required this.itemsInPiasters,
    required this.deliveryInPiasters,
    required this.extraInPiasters,
    this.distanceKm,
  });

  final int itemsInPiasters;

  /// Null before the database prices it.
  final int? deliveryInPiasters;
  final int extraInPiasters;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(int v) => Formatters.formatPiasters(v, lang);
    final int items = itemsInPiasters.clamp(0, 1 << 30);
    final int extra = extraInPiasters.clamp(0, 1 << 30);
    final int delivery = deliveryInPiasters ?? 0;
    final double? km = distanceKm;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          OfferTotalLine(label: l10n.requestItemsPrice, value: money(items)),
          OfferTotalLine(
            label: km == null
                ? l10n.requestCompanyDelivery
                : '${l10n.requestCompanyDelivery} · '
                      '${l10n.checkoutDistance(km.toStringAsFixed(1))}',
            value: deliveryInPiasters == null ? '—' : money(delivery),
          ),
          if (extra > 0)
            OfferTotalLine(
              label: l10n.requestRiderRaise,
              value: '+${money(extra)}',
            ),
          const Divider(height: 16),
          OfferTotalLine(
            label: l10n.cartTotal,
            value: money(items + delivery + extra),
            bold: true,
          ),
        ],
      ),
    );
  }
}
