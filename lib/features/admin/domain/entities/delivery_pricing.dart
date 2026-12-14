import 'package:equatable/equatable.dart';

/// How the company prices a delivery and splits its money. Amounts are in
/// piasters. The same rules run in the database (migration 0025).
///
/// * base fee: base + per km x road km, rounded to 50 piasters and kept
///   between the minimum and the maximum. Road km is the straight line
///   times [roadFactor].
/// * customer fee: the base fee changed by [adjustPercent] (-20 is a 20%
///   delivery offer, +10 a surcharge).
/// * the rider earns [riderSharePercent] of the base fee, less the app fee
///   ([appFeePercent] of that share). The company keeps the rest.
final class DeliveryPricing extends Equatable {
  const DeliveryPricing({
    required this.baseInPiasters,
    required this.perKmInPiasters,
    required this.minInPiasters,
    required this.maxInPiasters,
    this.roadFactor = 1.3,
    this.adjustPercent = 0,
    this.riderSharePercent = 80,
    this.appFeePercent = 1,
  });

  final int baseInPiasters;
  final int perKmInPiasters;
  final int minInPiasters;
  final int maxInPiasters;
  final double roadFactor;
  final int adjustPercent;
  final int riderSharePercent;
  final double appFeePercent;

  bool get isValid =>
      baseInPiasters >= 0 &&
      perKmInPiasters >= 0 &&
      minInPiasters >= 0 &&
      maxInPiasters >= minInPiasters &&
      maxInPiasters <= 1000000 &&
      roadFactor >= 1 &&
      roadFactor <= 3 &&
      adjustPercent >= -90 &&
      adjustPercent <= 100 &&
      riderSharePercent >= 0 &&
      riderSharePercent <= 100 &&
      appFeePercent >= 0 &&
      appFeePercent <= 50;

  /// The delivery's real value for [km] road kilometres.
  int feeFor(double km) {
    final int raw = baseInPiasters + (perKmInPiasters * km).round();
    final int rounded = (raw / 50).round() * 50;
    return rounded.clamp(minInPiasters, maxInPiasters);
  }

  /// What the customer pays for [km], after the offer or surcharge.
  int customerFeeFor(double km) {
    final double adjusted = feeFor(km) * (100 + adjustPercent) / 100;
    return ((adjusted / 50).round() * 50).clamp(0, 1 << 31);
  }

  /// The rider's share of a base fee, before the app fee.
  int riderShareOf(int baseFee) => (baseFee * riderSharePercent / 100).round();

  /// The app's cut, taken from the rider's share.
  int appFeeOf(int baseFee) =>
      (riderShareOf(baseFee) * appFeePercent / 100).round();

  /// What lands in the rider's wallet.
  int riderNetOf(int baseFee) => riderShareOf(baseFee) - appFeeOf(baseFee);

  /// What the company keeps from a [km] delivery.
  int companyMarginFor(double km) =>
      customerFeeFor(km) - riderNetOf(feeFor(km));

  DeliveryPricing copyWith({
    int? baseInPiasters,
    int? perKmInPiasters,
    int? minInPiasters,
    int? maxInPiasters,
    double? roadFactor,
    int? adjustPercent,
    int? riderSharePercent,
    double? appFeePercent,
  }) => DeliveryPricing(
    baseInPiasters: baseInPiasters ?? this.baseInPiasters,
    perKmInPiasters: perKmInPiasters ?? this.perKmInPiasters,
    minInPiasters: minInPiasters ?? this.minInPiasters,
    maxInPiasters: maxInPiasters ?? this.maxInPiasters,
    roadFactor: roadFactor ?? this.roadFactor,
    adjustPercent: adjustPercent ?? this.adjustPercent,
    riderSharePercent: riderSharePercent ?? this.riderSharePercent,
    appFeePercent: appFeePercent ?? this.appFeePercent,
  );

  @override
  List<Object?> get props => [
    baseInPiasters,
    perKmInPiasters,
    minInPiasters,
    maxInPiasters,
    roadFactor,
    adjustPercent,
    riderSharePercent,
    appFeePercent,
  ];
}
