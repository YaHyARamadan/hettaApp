import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/order_kind.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order_item.dart';

/// An order as the shop's staff see it: who ordered, where it goes and who
/// carries it.
final class StaffOrder extends Equatable {
  const StaffOrder({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.totalInPiasters,
    required this.paymentMethod,
    required this.addressText,
    required this.customerName,
    required this.customerPhone,
    required this.itemCount,
    this.latitude,
    this.longitude,
    this.riderName = '',
    this.hasRider = false,
    this.assignedToMe = false,
    this.pickupLatitude,
    this.pickupLongitude,
    this.pickupLabel = '',
    this.extraFeeInPiasters = 0,
    this.extraFeeStatus = ExtraFeeStatus.none,
    this.riderStep = RiderStep.accepted,
    this.pricePending = false,
    this.items = const [],
    this.subtotalInPiasters = 0,
    this.deliveryFeeInPiasters = 0,
    this.distanceKm,
    this.riderNetInPiasters = 0,
    this.storeName = '',
    this.storeNameEn = '',
    this.storeImageUrl = '',
    this.kind = OrderKind.market,
    this.requestText = '',
    this.customerRating,
    this.customerRatings = 0,
    this.priceExpiresAt,
    this.isPrivate = false,
    this.purchaseInPiasters,
    this.receiptUrl,
  });

  final String id;
  final OrderStatus status;
  final DateTime createdAt;
  final int totalInPiasters;
  final String paymentMethod;
  final String addressText;
  final String customerName;
  final String customerPhone;
  final int itemCount;
  final double? latitude;
  final double? longitude;
  final String riderName;
  final bool hasRider;

  /// True when the signed-in rider carries this order.
  final bool assignedToMe;

  /// Where the customer asked the order to be bought, when they did.
  final double? pickupLatitude;
  final double? pickupLongitude;
  final String pickupLabel;

  final int extraFeeInPiasters;
  final ExtraFeeStatus extraFeeStatus;

  /// The last step the rider marked.
  final RiderStep riderStep;

  /// The rider asked for a new total and the customer has not answered.
  final bool pricePending;

  /// What to buy, line by line.
  final List<StaffOrderItem> items;
  final int subtotalInPiasters;
  final int deliveryFeeInPiasters;

  /// Road km from the pickup to the door, when both are known.
  final double? distanceKm;

  /// What the signed-in rider would earn, after the app fee.
  final int riderNetInPiasters;

  /// The restaurant or shop the order comes from, when it has one, in
  /// Arabic and English.
  final String storeName;
  final String storeNameEn;

  /// The store's logo or cover, shown on the rider's card.
  final String storeImageUrl;

  final OrderKind kind;

  /// What the customer wrote, for an order made from an "order anything"
  /// request.
  final String requestText;

  /// What riders rated the customer (1-5), and how many times.
  final double? customerRating;
  final int customerRatings;

  /// When the price waiting for the customer runs out (10 minutes after
  /// it was asked).
  final DateTime? priceExpiresAt;

  /// A private order ("order anything", migration 0037): the rider buys
  /// the items and enters what they cost with the receipt.
  final bool isPrivate;

  /// What the items cost, once the rider entered it.
  final int? purchaseInPiasters;
  final String? receiptUrl;

  /// The rider carrying a private order still has to enter what the items
  /// cost before leaving the shop.
  bool get needsPurchase =>
      isPrivate &&
      isMine &&
      purchaseInPiasters == null &&
      (riderStep == RiderStep.accepted || riderStep == RiderStep.atStore);

  /// The customer has not answered the rider's extra fee yet.
  /// The customer has not answered a price yet: the order waits.
  bool get awaitingFeeAnswer =>
      extraFeeStatus == ExtraFeeStatus.proposed || pricePending;

  bool get hasPickup => pickupLatitude != null && pickupLongitude != null;

  bool get hasLocation => latitude != null && longitude != null;

  GeoPoint? get pickupPoint =>
      hasPickup ? GeoPoint(pickupLatitude!, pickupLongitude!) : null;

  GeoPoint? get dropPoint =>
      hasLocation ? GeoPoint(latitude!, longitude!) : null;

  /// The signed-in rider asked a higher price to take this order, and the
  /// order is held for them until the customer answers.
  bool get isMyPendingOffer =>
      assignedToMe && extraFeeStatus == ExtraFeeStatus.proposed;

  /// An order the signed-in rider carries (taken, not only offered on).
  bool get isMine => assignedToMe && !isMyPendingOffer;

  /// The store's name in [lang], falling back to the other language.
  String storeTitle(String lang) =>
      lang == 'en' && storeNameEn.isNotEmpty ? storeNameEn : storeName;

  @override
  List<Object?> get props => [
    id,
    status,
    createdAt,
    totalInPiasters,
    paymentMethod,
    addressText,
    customerName,
    customerPhone,
    itemCount,
    latitude,
    longitude,
    riderName,
    hasRider,
    assignedToMe,
    pickupLatitude,
    pickupLongitude,
    pickupLabel,
    extraFeeInPiasters,
    extraFeeStatus,
    riderStep,
    pricePending,
    items,
    subtotalInPiasters,
    deliveryFeeInPiasters,
    distanceKm,
    riderNetInPiasters,
    storeName,
    storeNameEn,
    storeImageUrl,
    kind,
    requestText,
    customerRating,
    customerRatings,
    priceExpiresAt,
    isPrivate,
    purchaseInPiasters,
    receiptUrl,
  ];
}
