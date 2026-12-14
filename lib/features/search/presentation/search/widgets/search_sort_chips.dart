import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_motion.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/search/domain/entities/search_sort.dart';
import 'package:material_ui/material_ui.dart';

/// Best match, lowest price, highest price: one pill is selected.
class SearchSortChips extends StatelessWidget {
  const SearchSortChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final SearchSort selected;
  final ValueChanged<SearchSort> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Map<SearchSort, String> labels = {
      SearchSort.relevance: l10n.searchSortBest,
      SearchSort.priceLowToHigh: l10n.searchSortPriceLow,
      SearchSort.priceHighToLow: l10n.searchSortPriceHigh,
    };
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        children: [
          for (final MapEntry(key: sort, value: label) in labels.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: InkWell(
                borderRadius: AppRadii.pill,
                onTap: () => onSelected(sort),
                child: AnimatedContainer(
                  duration: AppMotion.medium,
                  curve: AppMotion.emphasized,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sort == selected
                        ? AppColors.ink900
                        : AppColors.surface,
                    borderRadius: AppRadii.pill,
                    border: Border.all(
                      color: sort == selected
                          ? AppColors.ink900
                          : AppColors.line,
                    ),
                  ),
                  child: Text(
                    label,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: sort == selected
                          ? AppColors.onSecondary
                          : AppColors.ink700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
