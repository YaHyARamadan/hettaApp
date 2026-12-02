import 'package:hetta/features/orders/domain/entities/order_status.dart';
import 'package:hetta/features/orders/data/models/order_item_model.dart';
import 'package:hetta/features/orders/data/models/rider_model.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';

final class OrderTrackingModel {
  const OrderTrackingModel({
    required this.orderId,
    required this.status,
    required this.etaMinutes,
    required this.rider,
    required this.items,
  });

  final String orderId;
  final String status;
  final int etaMinutes;
  final RiderModel? rider;
  final List<OrderItemModel> items;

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

  OrderTracking toEntity() => OrderTracking(
    orderId: orderId,
    status: OrderStatus.values.asNameMap()[status] ?? OrderStatus.preparing,
    etaMinutes: etaMinutes,
    rider: rider?.toEntity(),
    items: [for (final item in items) item.toEntity()],
  );
}
