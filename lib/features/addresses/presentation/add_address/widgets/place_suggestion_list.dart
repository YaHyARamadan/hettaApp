import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/addresses/domain/entities/place.dart';
import 'package:material_ui/material_ui.dart';

/// The places a search found, as a cream card of tappable rows.
class PlaceSuggestionList extends StatelessWidget {
  const PlaceSuggestionList({
    super.key,
    required this.places,
    required this.onChosen,
  });

  final List<Place> places;
  final ValueChanged<Place> onChosen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Material(
      color: AppColors.surfaceCream,
      elevation: 3,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final Place place in places)
            ListTile(
              dense: true,
              leading: const Icon(
                AppIcons.location,
                color: AppColors.onSurface,
              ),
              title: Text(
                place.street,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              subtitle: place.city.isEmpty ? null : Text(place.city),
              onTap: () => onChosen(place),
            ),
        ],
      ),
    ),
  );
}
