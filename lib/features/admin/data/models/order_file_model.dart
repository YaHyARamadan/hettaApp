import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/domain/entities/order_chat_line.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/features/admin/domain/entities/order_person.dart';
import 'package:hetta/shared/data/models/payment_record_model.dart';
import 'package:hetta/shared/data/models/price_change_model.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order_item.dart';

/// Reads the `admin_order_details` answer (migration 0031).
abstract final class OrderFileModel {
  static OrderFile fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> o = _map(json['order']);
    final String id = '${o['id']}';
    final Map<String, dynamic>? store = _mapOrNull(json['store']);
    final Map<String, dynamic>? request = _mapOrNull(json['request']);
    final Map<String, dynamic>? rider = _mapOrNull(json['rider']);
    final List<dynamic>? events = json['events'] as List<dynamic>?;
    return OrderFile(
      id: id,
      status:
          OrderStatus.values.asNameMap()['${o['status']}'] ??
          OrderStatus.pending,
      createdAt: _time(o['created_at']),
      deliveredAt: o['delivered_at'] == null ? null : _time(o['delivered_at']),
      customer: _person(_map(json['customer'])),
      rider: rider == null ? null : _person(rider),
      paymentMethod: '${o['payment_method'] ?? 'cash'}',
      paymentReference: '${o['payment_reference'] ?? ''}',
      subtotalInPiasters: _int(o['subtotal_piasters']),
      deliveryFeeInPiasters: _int(o['delivery_fee_piasters']),
      discountInPiasters: _int(o['discount_piasters']),
      creditInPiasters: _int(o['credit_piasters']),
      extraFeeInPiasters: _int(o['extra_fee_piasters']),
      extraFeeStatus: ExtraFeeStatus.parse(o['extra_fee_status']),
      totalInPiasters: _int(o['total_piasters']),
      addressText: '${o['address_text'] ?? ''}',
      pickupLabel: '${o['pickup_label'] ?? request?['pickup_label'] ?? ''}',
      storeNameEn: '${store?['name_en'] ?? ''}',
      storeNameAr: '${store?['name_ar'] ?? ''}',
      distanceKm: double.tryParse('${o['distance_km']}'),
      riderFeeInPiasters: int.tryParse('${o['rider_fee_piasters']}'),
      pickupPhotoUrl: _textOrNull(o['pickup_photo_url']),
      rating: int.tryParse('${o['rating']}'),
      items: [
        for (final Object? row in json['items'] as List<dynamic>? ?? [])
          _item(_map(row)),
      ],
      requestText: '${request?['description'] ?? ''}',
      requestKind: '${request?['kind'] ?? ''}',
      chat: [
        for (final Object? row in json['messages'] as List<dynamic>? ?? [])
          _line(_map(row)),
      ],
      timeline: events == null
          ? null
          : [for (final Object? row in events) _event(id, _map(row))],
    );
  }

  static OrderPerson _person(Map<String, dynamic> row) => OrderPerson(
    id: '${row['id'] ?? ''}',
    name: '${row['name'] ?? ''}',
    phone: '${row['phone'] ?? ''}',
    email: '${row['email'] ?? ''}',
    averageRating: double.tryParse('${row['average']}'),
    ratings: _int(row['ratings']),
  );

  static StaffOrderItem _item(Map<String, dynamic> row) => StaffOrderItem(
    name: '${row['name'] ?? ''}',
    quantity: _int(row['quantity']),
    size: '${row['size_name'] ?? ''}',
    addOns: '${row['add_on_names'] ?? ''}',
    unitInPiasters: _int(row['unit_price_piasters']),
    note: '${row['note'] ?? ''}',
  );

  static OrderChatLine _line(Map<String, dynamic> row) {
    final String kind = '${row['kind'] ?? 'text'}';
    final String body = '${row['body'] ?? ''}';
    return OrderChatLine(
      id: '${row['id']}',
      side: ChatSide.parse(row['sender']),
      senderName: '${row['sender_name'] ?? ''}',
      body: body,
      sentAt: _time(row['created_at']),
      step: kind == 'step' ? RiderStep.parse(body) : null,
      price: kind == 'price' ? PriceChangeModel.fromChatBody(body) : null,
      payment: kind == 'payment' ? PaymentRecordModel.fromChatBody(body) : null,
      photoUrl: kind == 'photo' ? body : null,
    );
  }

  static ActivityEntry _event(String orderId, Map<String, dynamic> row) =>
      ActivityEntry(
        orderId: orderId,
        actorName: '${row['actor_name'] ?? ''}',
        actorRole: '${row['actor_role'] ?? ''}',
        kind: '${row['kind'] ?? ''}',
        detail: '${row['detail'] ?? ''}',
        at: _time(row['created_at']),
      );

  static Map<String, dynamic> _map(Object? value) =>
      _mapOrNull(value) ?? const {};

  static Map<String, dynamic>? _mapOrNull(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : null;

  static int _int(Object? value) => int.tryParse('$value') ?? 0;

  static String? _textOrNull(Object? value) {
    final String text = '${value ?? ''}'.trim();
    return text.isEmpty ? null : text;
  }

  static DateTime _time(Object? value) =>
      DateTime.tryParse('$value')?.toLocal() ??
      DateTime.fromMillisecondsSinceEpoch(0);
}
