import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_quantity_stepper.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppNetworkImage(
            source: item.product.imageUrl,
            width: 80,
            height: 80,
            fit: BoxFit.contain,
            borderRadius: BorderRadius.circular(16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                if (_options.isNotEmpty)
                  Text(
                    _options,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  Formatters.formatPiasters(item.totalInPiasters, lang),
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                AppQuantityStepper(
                  quantity: item.quantity,
                  onIncrement: onIncrement,
                  onDecrement: onDecrement,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).cartRemoveItem,
            onPressed: onRemove,
            icon: const Icon(AppIcons.delete, color: AppColors.onSurface),
          ),
        ],
      ),
    );
  }
}
