import 'package:hetta/core/l10n/app_localizations.dart';

/// The reason under a price change. A company re-price is stored as
/// `distance:<km>` and reads as "Distance 3.2 km"; anything else is the
/// rider's own words.
String priceReasonText(AppLocalizations l10n, String reason) {
  if (reason.startsWith('distance:')) {
    return l10n.priceReasonDistance(reason.substring('distance:'.length));
  }
  return reason;
}
