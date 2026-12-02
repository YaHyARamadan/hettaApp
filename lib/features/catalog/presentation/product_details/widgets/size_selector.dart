import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/catalog/domain/entities/product_option.dart';
import 'package:material_ui/material_ui.dart';

/// One choice per size; the selected one is filled yellow.
class SizeSelector extends StatelessWidget {
  const SizeSelector({
    super.key,
    required this.sizes,
    required this.selectedId,
    required this.onSelected,
  });

  final List<ProductOption> sizes;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (int index = 0; index < sizes.length; index++) ...[
        if (index > 0) const SizedBox(width: 8),
        Expanded(
          child: _SizeOption(
            option: sizes[index],
            selected: sizes[index].id == selectedId,
            onTap: () => onSelected(sizes[index].id),
          ),
        ),
      ],
    ],
  );
}

class _SizeOption extends StatelessWidget {
  const _SizeOption({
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
        color: selected ? AppColors.primary : AppColors.surfaceCream,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  option.name,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: AppColors.onSurface,
                  ),
                ),
                if (option.priceDeltaInPiasters > 0)
                  Text(
                    '+ ${Formatters.formatPiasters(option.priceDeltaInPiasters, lang)}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onSurface.withValues(alpha: 0.6),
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
