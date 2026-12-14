import 'package:equatable/equatable.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/domain/entities/order_chat_line.dart';
import 'package:hetta/features/admin/domain/entities/order_person.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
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
