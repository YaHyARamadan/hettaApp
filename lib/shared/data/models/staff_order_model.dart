import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/order_kind.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/domain/entities/staff_order_item.dart';

int _int(Object? value) => int.tryParse('${value ?? 0}') ?? 0;

/// Maps a row of the `staff_orders()` function.
abstract final class StaffOrderModel {
  static StaffOrder fromJson(Map<String, dynamic> json, {String? myId}) {
    final String riderId = '${json['rider_id'] ?? ''}';
    final OrderStatus status =
        OrderStatus.values.asNameMap()['${json['status']}'] ??
        OrderStatus.pending;
    return StaffOrder(
      id: '${json['id']}',
      status: status,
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
      riderStep: RiderStep.resolve(json['rider_step'], status),
      pricePending: json['price_pending'] == true,
      items: [
        if (json['items'] case final List<dynamic> rows)
          for (final Object? row in rows)
            if (row is Map)
              StaffOrderItem(
                name: '${row['name'] ?? ''}',
                quantity: _int(row['quantity']),
                size: '${row['size'] ?? ''}',
                addOns: '${row['add_ons'] ?? ''}',
                unitInPiasters: _int(row['unit_piasters']),
                note: '${row['note'] ?? ''}',
              ),
      ],
      subtotalInPiasters: _int(json['subtotal_piasters']),
      deliveryFeeInPiasters: _int(json['delivery_fee_piasters']),
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      riderNetInPiasters: _int(json['rider_net_piasters']),
      storeName: '${json['store_name'] ?? ''}',
      storeNameEn: '${json['store_name_en'] ?? ''}',
      storeImageUrl: '${json['store_image'] ?? ''}',
      kind: OrderKind.parse(json['kind'] ?? 'market'),
      requestText: '${json['request_text'] ?? ''}',
      customerRating: double.tryParse('${json['customer_rating']}'),
      customerRatings: _int(json['customer_ratings']),
      priceExpiresAt: DateTime.tryParse('${json['price_expires_at']}')
          ?.toLocal(),
      isPrivate: json['is_custom'] == true,
      purchaseInPiasters: json['purchase_piasters'] == null
          ? null
          : _int(json['purchase_piasters']),
      receiptUrl: switch (json['receipt_url']) {
        final String url when url.isNotEmpty => url,
        _ => null,
      },
    );
  }
}
