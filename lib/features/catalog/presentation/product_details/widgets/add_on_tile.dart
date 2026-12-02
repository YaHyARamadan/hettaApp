import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/catalog/domain/entities/product_option.dart';
import 'package:material_ui/material_ui.dart';

/// An add-on with its price and a checkbox in the corner.
class AddOnTile extends StatelessWidget {
  const AddOnTile({
    super.key,
    required this.addOn,
    required this.selected,
    required this.onTap,
  });

  final ProductOption addOn;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return Semantics(
      checked: selected,
      child: AppSurfaceCard(
        onTap: onTap,
        selected: selected,
        borderRadius: 16,
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: Icon(
                selected
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                size: 20,
                color: selected
                    ? AppColors.onSurface
                    : AppColors.onSurface.withValues(alpha: 0.4),
              ),
            ),
            Text(
              addOn.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            Text(
              '+ ${Formatters.formatPiasters(addOn.priceDeltaInPiasters, lang)}',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
