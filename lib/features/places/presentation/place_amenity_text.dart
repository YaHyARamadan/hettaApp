import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:material_ui/material_ui.dart';

/// Names and icons of a place's amenities, for its page and the editor.
abstract final class PlaceAmenityText {
  static String label(AppLocalizations l10n, PlaceAmenity amenity) =>
      switch (amenity) {
        PlaceAmenity.wifi => l10n.amenityWifi,
        PlaceAmenity.parking => l10n.amenityParking,
        PlaceAmenity.outdoor => l10n.amenityOutdoor,
        PlaceAmenity.family => l10n.amenityFamily,
        PlaceAmenity.ac => l10n.amenityAc,
        PlaceAmenity.accessible => l10n.amenityAccessible,
        PlaceAmenity.smoking => l10n.amenitySmoking,
        PlaceAmenity.kids => l10n.amenityKids,
      };

  static IconData icon(PlaceAmenity amenity) => switch (amenity) {
    PlaceAmenity.wifi => AppIcons.wifi,
    PlaceAmenity.parking => AppIcons.parking,
    PlaceAmenity.outdoor => AppIcons.outdoorSeating,
    PlaceAmenity.family => AppIcons.family,
    PlaceAmenity.ac => AppIcons.airConditioning,
    PlaceAmenity.accessible => AppIcons.accessible,
    PlaceAmenity.smoking => AppIcons.smoking,
    PlaceAmenity.kids => AppIcons.kids,
  };
}
