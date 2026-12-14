import 'package:equatable/equatable.dart';

/// The period the admin looks at.
enum StatsPeriod {
  today,
  week,
  month,
  year;

  /// [from, to) for this period, ending now.
  (DateTime, DateTime) rangeEndingAt(DateTime now) {
    final DateTime day = DateTime(now.year, now.month, now.day);
    final DateTime from = switch (this) {
      StatsPeriod.today => day,
      StatsPeriod.week => day.subtract(const Duration(days: 6)),
      StatsPeriod.month => DateTime(now.year, now.month),
      StatsPeriod.year => DateTime(now.year),
    };
    return (from, now.add(const Duration(minutes: 1)));
  }
}

/// One rider's delivered orders in the period, and the money they made for
/// everyone. Amounts in piasters.
final class RiderDeliveryStats extends Equatable {
  const RiderDeliveryStats({
    required this.riderName,
    required this.orders,
    required this.items,
    required this.km,
    required this.goodsInPiasters,
    required this.deliveryInPiasters,
    required this.discountInPiasters,
    required this.riderEarningsInPiasters,
    required this.appFeesInPiasters,
    required this.companyMarginInPiasters,
    this.riderId,
  });

  final String? riderId;
  final String riderName;
  final int orders;
  final int items;
  final double km;

  /// What the customers paid for the goods.
  final int goodsInPiasters;

  /// What the customers paid for delivery (raises included).
  final int deliveryInPiasters;
  final int discountInPiasters;

  /// Net, after the app fee: what went to the rider.
  final int riderEarningsInPiasters;

  /// The app fee taken from the riders' share.
  final int appFeesInPiasters;

  /// Delivery money the company kept (the app fee is part of it).
  final int companyMarginInPiasters;

  @override
  List<Object?> get props => [
    riderId,
    riderName,
    orders,
    items,
    km,
    goodsInPiasters,
    deliveryInPiasters,
    discountInPiasters,
    riderEarningsInPiasters,
    appFeesInPiasters,
    companyMarginInPiasters,
  ];
}

/// The period's totals and the per-rider rows.
final class DeliveryStats extends Equatable {
  const DeliveryStats({required this.period, required this.riders});

  final StatsPeriod period;
  final List<RiderDeliveryStats> riders;

  int _sum(int Function(RiderDeliveryStats r) pick) =>
      riders.fold(0, (sum, r) => sum + pick(r));

  int get orders => _sum((r) => r.orders);
  int get items => _sum((r) => r.items);
  double get km => riders.fold(0, (sum, r) => sum + r.km);
  int get goods => _sum((r) => r.goodsInPiasters);
  int get delivery => _sum((r) => r.deliveryInPiasters);
  int get discounts => _sum((r) => r.discountInPiasters);
  int get riderEarnings => _sum((r) => r.riderEarningsInPiasters);
  int get appFees => _sum((r) => r.appFeesInPiasters);
  int get companyMargin => _sum((r) => r.companyMarginInPiasters);

  @override
  List<Object?> get props => [period, riders];
}
