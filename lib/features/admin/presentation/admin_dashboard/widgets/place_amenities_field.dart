import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/presentation/place_amenity_text.dart';
import 'package:material_ui/material_ui.dart';

/// The amenities a place's page shows, picked as chips. Keys saved before
/// that the app no longer knows are kept.
class PlaceAmenitiesField extends StatelessWidget {
  const PlaceAmenitiesField({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  void _toggle(PlaceAmenity amenity, bool on) => onChanged([
    for (final String key in selected)
      if (key != amenity.name) key,
    if (on) amenity.name,
  ]);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.storeAmenities,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final PlaceAmenity amenity in PlaceAmenity.values)
              FilterChip(
                avatar: Icon(PlaceAmenityText.icon(amenity), size: 18),
                label: Text(PlaceAmenityText.label(l10n, amenity)),
                selected: selected.contains(amenity.name),
                onSelected: (on) => _toggle(amenity, on),
              ),
          ],
        ),
      ],
    );
  }
}
