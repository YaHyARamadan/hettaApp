import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A star and the place's rating out of 5, read as one phrase.
class PlaceRatingTag extends StatelessWidget {
  const PlaceRatingTag({super.key, required this.rating, this.large = false});

  final double rating;

  /// The page header's size; the card's is the small one.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final String value = rating.toStringAsFixed(1);
    return Semantics(
      label: AppLocalizations.of(context).placeRatingLabel(value),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.star, size: large ? 20 : 16, color: AppColors.star),
          const SizedBox(width: 2),
          Text(
            value,
            style: (large ? AppTextStyles.body : AppTextStyles.caption)
                .copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ],
      ),
    );
  }
}
