import 'package:equatable/equatable.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/domain/entities/order_chat_line.dart';
import 'package:hetta/features/admin/domain/entities/order_person.dart';
import 'package:hetta/shared/data/models/payment_record_model.dart';
import 'package:hetta/shared/data/models/price_change_model.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order_item.dart';

/// Everything about one order, for the admin who checks it or steps in:
/// the people, what was asked, the money, the whole chat and the timeline.
final class OrderFile extends Equatable {
  const OrderFile({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.customer,
    required this.paymentMethod,
    required this.subtotalInPiasters,
    required this.deliveryFeeInPiasters,
    required this.totalInPiasters,
    this.discountInPiasters = 0,
    this.creditInPiasters = 0,
    this.extraFeeInPiasters = 0,
    this.extraFeeStatus = ExtraFeeStatus.none,
    this.paymentReference = '',
    this.addressText = '',
    this.pickupLabel = '',
    this.storeNameEn = '',
    this.storeNameAr = '',
    this.distanceKm,
    this.riderFeeInPiasters,
    this.pickupPhotoUrl,
    this.rating,
    this.deliveredAt,
    this.rider,
    this.items = const [],
    this.requestText = '',
    this.requestKind = '',
    this.chat = const [],
    this.timeline,
  });

  final String id;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime? deliveredAt;
  final OrderPerson customer;
  final OrderPerson? rider;

  /// cash, card, instapay, vodafone_cash or wallet.
  final String paymentMethod;
  final String paymentReference;
  final int subtotalInPiasters;
  final int deliveryFeeInPiasters;
  final int discountInPiasters;

  /// Hetta credit the customer spent on it.
  final int creditInPiasters;
  final int extraFeeInPiasters;
  final ExtraFeeStatus extraFeeStatus;
  final int totalInPiasters;

  final String addressText;
  final String pickupLabel;
  final String storeNameEn;
  final String storeNameAr;
  final double? distanceKm;

  /// What the rider is paid from (the delivery's base fee plus raises).
  final int? riderFeeInPiasters;

  /// The photo the rider took at pickup.
  final String? pickupPhotoUrl;

  /// The customer's stars for this delivery.
  final int? rating;

  /// What the customer bought from the menu...
  final List<StaffOrderItem> items;

  /// ...or, for "order anything", what they wrote and the kind of errand.
  final String requestText;
  final String requestKind;

  final List<OrderChatLine> chat;

  /// Every change, oldest first. Null for a manager: the timeline names the
  /// staff who acted, so it is the main admin's, like the activity log.
  final List<ActivityEntry>? timeline;

  bool get isOpen =>
      status != OrderStatus.delivered && status != OrderStatus.cancelled;

  bool get isRequest => requestText.isNotEmpty;

  factory OrderFile.fromJson(Map<String, dynamic> json) {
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

  @override
  List<Object?> get props => [
    id,
    status,
    createdAt,
    deliveredAt,
    customer,
    rider,
    paymentMethod,
    paymentReference,
    subtotalInPiasters,
    deliveryFeeInPiasters,
    discountInPiasters,
    creditInPiasters,
    extraFeeInPiasters,
    extraFeeStatus,
    totalInPiasters,
    addressText,
    pickupLabel,
    storeNameEn,
    storeNameAr,
    distanceKm,
    riderFeeInPiasters,
    pickupPhotoUrl,
    rating,
    items,
    requestText,
    requestKind,
    chat,
    timeline,
  ];
}
