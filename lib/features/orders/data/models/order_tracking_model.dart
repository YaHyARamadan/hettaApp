import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/price_change.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/features/orders/data/models/order_item_model.dart';
import 'package:hetta/features/orders/data/models/rider_model.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';
import 'package:hetta/features/orders/domain/entities/tracking_map.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

final class OrderTrackingModel {
  const OrderTrackingModel({
    required this.orderId,
    required this.status,
    required this.etaMinutes,
    required this.rider,
    required this.items,
    this.map = const TrackingMap(),
    this.extraFeeInPiasters = 0,
    this.extraFeeStatus = '',
    this.riderStep = '',
    this.priceChange,
    this.totalInPiasters = 0,
  });

  final String orderId;
  final String status;
  final int etaMinutes;
  final RiderModel? rider;
  final List<OrderItemModel> items;
  final TrackingMap map;
  final int extraFeeInPiasters;
  final String extraFeeStatus;
  final String riderStep;
  final PriceChange? priceChange;
  final int totalInPiasters;

  /// Reads a row of the `order_live_map` function.
  static TrackingMap mapFromJson(Map<String, dynamic>? row) {
    GeoPoint? point(String lat, String lng) {
      final num? a = row?[lat] as num?;
      final num? b = row?[lng] as num?;
      return a == null || b == null
          ? null
          : GeoPoint(a.toDouble(), b.toDouble());
    }

    return TrackingMap(
      destination: point('dest_lat', 'dest_lng'),
      pickup: point('pickup_lat', 'pickup_lng'),
      pickupLabel: '${row?['pickup_label'] ?? ''}',
      rider: point('rider_lat', 'rider_lng'),
    );
  }

  factory OrderTrackingModel.fromJson(Map<String, dynamic> json) {
    final Object? rider = json['rider'];
    final Object? items = json['items'];
    return OrderTrackingModel(
      orderId: '${json['orderId'] ?? ''}',
      status: '${json['status'] ?? ''}',
      etaMinutes: int.tryParse('${json['etaMinutes'] ?? 0}') ?? 0,
      rider: rider is Map
          ? RiderModel.fromJson(Map<String, dynamic>.from(rider))
          : null,
      items: [
        if (items is List)
          for (final Object? item in items)
            if (item is Map)
              OrderItemModel.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }

  OrderTracking toEntity() {
    final OrderStatus parsed =
        OrderStatus.values.asNameMap()[status] ?? OrderStatus.preparing;
    return OrderTracking(
      orderId: orderId,
      status: parsed,
      etaMinutes: etaMinutes,
      rider: rider?.toEntity(),
      items: [for (final item in items) item.toEntity()],
      map: map,
      extraFeeInPiasters: extraFeeInPiasters,
      extraFeeStatus: ExtraFeeStatus.parse(extraFeeStatus),
      riderStep: rider == null ? null : RiderStep.resolve(riderStep, parsed),
      priceChange: priceChange,
      totalInPiasters: totalInPiasters,
    );
  }
}
