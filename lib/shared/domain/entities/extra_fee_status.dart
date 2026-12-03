/// A rider may ask for an extra fee when taking an order (a far shop, a
/// heavy load). The customer accepts it, or declines and the order goes back
/// to the other riders.
enum ExtraFeeStatus {
  none,
  proposed,
  accepted,
  declined;

  static ExtraFeeStatus parse(Object? value) =>
      ExtraFeeStatus.values.asNameMap()['$value'] ?? ExtraFeeStatus.none;
}
