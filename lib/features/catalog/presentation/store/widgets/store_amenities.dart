import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_amenity_chip.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/presentation/place_amenity_text.dart';
import 'package:material_ui/material_ui.dart';

/// What the place offers (Wi-Fi, parking…), as chips. Keys the app does not
/// know are left out.
class StoreAmenities extends StatelessWidget {
  const StoreAmenities({super.key, required this.keys, this.titled = true});

  final List<String> keys;

  /// Off under the store's tabs, which already name the part.
  final bool titled;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<PlaceAmenity> amenities = [
      for (final String key in keys) ?PlaceAmenity.parse(key),
    ];
    if (amenities.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titled) AppSectionHeader(title: l10n.storeAmenities),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final PlaceAmenity amenity in amenities)
              StoreAmenityChip(
                icon: PlaceAmenityText.icon(amenity),
                label: PlaceAmenityText.label(l10n, amenity),
              ),
          ],
        ),
      ],
    );
  }
}
