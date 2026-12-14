import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/core/widgets/app_item_note.dart';
import 'package:material_ui/material_ui.dart';

/// A product of the order: image, name, price and quantity.
class OrderLineTile extends StatelessWidget {
  const OrderLineTile({super.key, required this.line});

  final OrderLine line;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          AppNetworkImage(
            source: line.imageUrl,
            width: 56,
            height: 56,
            fit: BoxFit.contain,
            borderRadius: BorderRadius.circular(12),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                if (line.optionsLabel.isNotEmpty)
                  Text(
                    line.optionsLabel,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.ink500,
                    ),
                  ),
                // A private order's line is its own note.
                if (line.note.isNotEmpty && line.note != line.name)
                  AppItemNote(note: line.note),
                // Not priced yet: a private order before the purchase.
                if (line.unitPriceInPiasters > 0)
                  Text(
                    Formatters.formatPiasters(line.unitPriceInPiasters, lang),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),
          Text(
            AppLocalizations.of(context).orderDetailsQuantity(line.quantity),
            style: AppTextStyles.body.copyWith(
              color: AppColors.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
