import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/shared/domain/entities/product_option.dart';
import 'package:material_ui/material_ui.dart';

class SizeOption extends StatelessWidget {
  const SizeOption({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final ProductOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardAll,
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.line,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  option.name,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.onPrimary : AppColors.onSurface,
                  ),
                ),
                if (option.priceDeltaInPiasters > 0)
                  Text(
                    '+ ${Formatters.formatPiasters(option.priceDeltaInPiasters, lang)}',
                    style: AppTextStyles.caption.copyWith(
                      color: selected ? AppColors.onPrimary : AppColors.ink500,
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
