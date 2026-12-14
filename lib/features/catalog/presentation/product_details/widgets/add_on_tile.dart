import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/shared/domain/entities/product_option.dart';
import 'package:material_ui/material_ui.dart';

/// One add-on row: a checkbox, its name and what it adds to the price.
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
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 22,
                  color: selected ? AppColors.onSurface : AppColors.ink300,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    addOn.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                Text(
                  '+ ${Formatters.formatPiasters(addOn.priceDeltaInPiasters, lang)}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
