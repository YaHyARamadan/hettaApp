import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/widgets/app_quick_add_button.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_discount_badge.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:material_ui/material_ui.dart';

/// A product tile: image, name, price and a quick-add button. Used on home
/// and in search results.
class AppProductCard extends StatelessWidget {
  const AppProductCard({
    super.key,
    required this.name,
    required this.priceInPiasters,
    required this.imageUrl,
    required this.addLabel,
    required this.onAdd,
    this.onTap,
    this.heroTag,
    this.originalPriceInPiasters,
  });

  /// The price before a discount; shows the old price struck through and a
  /// discount badge when it is above [priceInPiasters].
  final int? originalPriceInPiasters;

  /// Set to fly the picture into the product page.
  final Object? heroTag;

  final String name;
  final int priceInPiasters;
  final String imageUrl;
  final String addLabel;
  final VoidCallback onAdd;

  /// Opens the product; the card isn't tappable without it.
  final VoidCallback? onTap;

  int? get _discountPercent {
    final int? original = originalPriceInPiasters;
    if (original == null || original <= priceInPiasters) return null;
    return ((original - priceInPiasters) * 100 / original).round();
  }

  @override
  Widget build(BuildContext context) {
    final String languageCode = Localizations.localeOf(context).languageCode;
    final int? discount = _discountPercent;
    final Widget image = AppNetworkImage(
      source: imageUrl,
      fit: AppNetworkImage.pictureFit(imageUrl),
      borderRadius: BorderRadius.circular(12),
    );
    final Widget picture = heroTag == null
        ? image
        : Hero(tag: heroTag!, child: image);
    return AppPressable(
      enabled: onTap != null,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardAll,
          side: BorderSide(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(child: picture),
                      if (discount != null)
                        PositionedDirectional(
                          top: 0,
                          start: 0,
                          child: AppDiscountBadge(
                            percent: discount,
                            compact: true,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                if (discount != null)
                  Text(
                    Formatters.formatPiasters(
                      originalPriceInPiasters!,
                      languageCode,
                    ),
                    maxLines: 1,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 11,
                      color: AppColors.ink500,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Formatters.formatCurrency(
                          priceInPiasters / 100,
                          languageCode,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    AppQuickAddButton(label: addLabel, onTap: onAdd),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
