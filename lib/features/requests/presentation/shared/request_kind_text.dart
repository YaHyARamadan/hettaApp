import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:material_ui/material_ui.dart';

/// Names, icons and example wording of the request kinds, for the customer
/// writing a request and the rider pricing one.
abstract final class RequestKindText {
  static String label(AppLocalizations l10n, RequestKind kind) =>
      switch (kind) {
        RequestKind.restaurant => l10n.requestKindRestaurant,
        RequestKind.market => l10n.requestKindMarket,
        RequestKind.parcel => l10n.requestKindParcel,
        RequestKind.other => l10n.requestKindOther,
      };

  static IconData icon(RequestKind kind) => switch (kind) {
    RequestKind.restaurant => AppIcons.restaurant,
    RequestKind.market => AppIcons.market,
    RequestKind.parcel => AppIcons.mail,
    RequestKind.other => AppIcons.bag,
  };

  /// The example in the description field.
  static String hint(AppLocalizations l10n, RequestKind? kind) =>
      switch (kind) {
        RequestKind.restaurant => l10n.requestHintRestaurant,
        RequestKind.parcel => l10n.requestHintParcel,
        _ => l10n.requestHint,
      };
}
