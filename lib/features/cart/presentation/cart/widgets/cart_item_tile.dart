import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_quantity_stepper.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/core/widgets/app_item_note.dart';
import 'package:material_ui/material_ui.dart';

/// A cart line: image, name, options, price, quantity and remove.
class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  String get _options => [
    ?item.size?.name,
    for (final addOn in item.addOns) addOn.name,
  ].join(' • ');

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppNetworkImage(
            source: item.product.imageUrl,
            width: 56,
            height: 56,
            fit: AppNetworkImage.pictureFit(item.product.imageUrl),
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: AppLocalizations.of(context).cartRemoveItem,
                      onPressed: onRemove,
                      visualDensity: VisualDensity.compact,
                      iconSize: 20,
                      icon: Icon(AppIcons.delete, color: AppColors.ink500),
                    ),
                  ],
                ),
                if (_options.isNotEmpty)
                  Text(
                    _options,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.ink500,
                    ),
                  ),
                if (item.note.isNotEmpty) AppItemNote(note: item.note),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Formatters.formatPiasters(item.totalInPiasters, lang),
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: AppRadii.cardAll,
                        border: Border.all(color: AppColors.line),
                      ),
                      child: AppQuantityStepper(
                        quantity: item.quantity,
                        onIncrement: onIncrement,
                        onDecrement: onDecrement,
                        compact: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
