import 'package:equatable/equatable.dart';
import 'package:hetta/features/orders/domain/entities/order_item.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/price_change.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/features/orders/domain/entities/rider.dart';
import 'package:hetta/features/orders/domain/entities/tracking_map.dart';

final class OrderTracking extends Equatable {
  const OrderTracking({
    required this.orderId,
    required this.status,
    required this.etaMinutes,
    required this.rider,
    required this.items,
    this.map = const TrackingMap(),
    this.extraFeeInPiasters = 0,
    this.extraFeeStatus = ExtraFeeStatus.none,
    this.riderStep,
    this.priceChange,
    this.totalInPiasters = 0,
  });

  final String orderId;
  final OrderStatus status;
  final int etaMinutes;
  final Rider? rider;
  final List<OrderItem> items;
  final TrackingMap map;

  /// An extra fee the rider asked for, and whether the customer answered.
  final int extraFeeInPiasters;
  final ExtraFeeStatus extraFeeStatus;

  /// The last step the rider marked; null until a rider takes the order.
  final RiderStep? riderStep;

  /// A new total the rider asked for that waits for the customer.
  final PriceChange? priceChange;

  /// What the customer pays now. It moves when a private order's receipt
  /// is in, so the order page re-reads its totals.
  final int totalInPiasters;

  @override
  List<Object?> get props => [
    orderId,
    status,
    etaMinutes,
    rider,
    items,
    map,
    extraFeeInPiasters,
    extraFeeStatus,
    riderStep,
    priceChange,
    totalInPiasters,
  ];
}
