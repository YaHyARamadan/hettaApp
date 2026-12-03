import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

/// Maps a row of the `staff_orders()` function.
abstract final class StaffOrderModel {
  static StaffOrder fromJson(Map<String, dynamic> json, {String? myId}) {
    final String riderId = '${json['rider_id'] ?? ''}';
    return StaffOrder(
      id: '${json['id']}',
      status:
          OrderStatus.values.asNameMap()['${json['status']}'] ??
          OrderStatus.pending,
      createdAt:
          DateTime.tryParse('${json['created_at']}')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      totalInPiasters: int.tryParse('${json['total_piasters'] ?? 0}') ?? 0,
      paymentMethod: '${json['payment_method'] ?? 'cash'}',
      addressText: '${json['address_text'] ?? ''}',
      customerName: '${json['customer_name'] ?? ''}',
      customerPhone: '${json['customer_phone'] ?? ''}',
      itemCount: int.tryParse('${json['item_count'] ?? 0}') ?? 0,
      latitude: (json['lat'] as num?)?.toDouble(),
      longitude: (json['lng'] as num?)?.toDouble(),
      riderName: '${json['rider_name'] ?? ''}',
      hasRider: riderId.isNotEmpty,
      assignedToMe: myId != null && riderId == myId,
      pickupLatitude: (json['pickup_lat'] as num?)?.toDouble(),
      pickupLongitude: (json['pickup_lng'] as num?)?.toDouble(),
      pickupLabel: '${json['pickup_label'] ?? ''}',
      extraFeeInPiasters:
          int.tryParse('${json['extra_fee_piasters'] ?? 0}') ?? 0,
      extraFeeStatus: ExtraFeeStatus.parse(json['extra_fee_status']),
    );
  }
}
