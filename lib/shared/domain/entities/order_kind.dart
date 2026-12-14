/// What a delivery is, as the rider sees it before taking it: a meal from a
/// restaurant, shopping from a market, or a parcel. [other] is an "order
/// anything" request made before the customer was asked (December 2026).
enum OrderKind {
  restaurant,
  market,
  parcel,
  other;

  static OrderKind parse(Object? value) =>
      OrderKind.values.asNameMap()['$value'] ?? OrderKind.other;
}
