import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/shared/domain/entities/order_kind.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

/// How an order is named on the rider's pages.
abstract final class RiderOrderText {
  static String kind(AppLocalizations l10n, OrderKind kind) => switch (kind) {
    OrderKind.restaurant => l10n.workKindRestaurant,
    OrderKind.market => l10n.workKindMarket,
    OrderKind.parcel || OrderKind.other => l10n.workKindParcel,
  };

  /// The store's name, or the kind of order.
  static String title(AppLocalizations l10n, StaffOrder order, String lang) {
    final String store = order.storeTitle(lang);
    return store.isNotEmpty ? store : kind(l10n, order.kind);
  }

  /// Where the order is picked up.
  static String from(AppLocalizations l10n, StaffOrder order, String lang) {
    final String store = order.storeTitle(lang);
    if (store.isNotEmpty) return store;
    if (order.pickupLabel.isNotEmpty) return order.pickupLabel;
    return l10n.riderPickupHetta;
  }
}
