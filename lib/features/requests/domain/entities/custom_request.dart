import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

enum RequestStatus {
  open,
  accepted,
  cancelled;

  static RequestStatus parse(Object? value) =>
      RequestStatus.values.asNameMap()['$value'] ?? RequestStatus.open;
}

/// The kind of errand, chosen by the customer so the rider knows what the
/// job is before pricing it. [other] is for requests made before it was
/// asked (December 2026).
enum RequestKind {
  restaurant,
  market,
  parcel,
  other;

  /// The kinds a customer picks from.
  static const List<RequestKind> choices = [restaurant, market, parcel];

  static RequestKind parse(Object? value) =>
      RequestKind.values.asNameMap()['$value'] ?? RequestKind.other;

  /// The categories whose places sell groceries rather than meals.
  static const Set<String> _marketCategories = {
    'groceries',
    'grocery',
    'market',
    'supermarket',
    'essentials',
    'fruits',
    'drinks',
    'snacks',
    'pharmacy',
  };

  /// An order written from a partner place's page: groceries for a shop,
  /// a meal for anything else.
  static RequestKind forPlaceCategory(String categoryId) =>
      _marketCategories.contains(categoryId.trim().toLowerCase())
      ? market
      : restaurant;
}

/// "Order anything": what the customer wants and where to buy it. Riders
/// answer with price offers.
final class CustomRequest extends Equatable {
  const CustomRequest({
    required this.id,
    required this.description,
    required this.pickupLabel,
    required this.pickup,
    required this.status,
    required this.createdAt,
    this.orderId,
    this.dropLabel = '',
    this.drop,
    this.myOfferInPiasters,
    this.offerCount = 0,
    this.myExtraInPiasters,
    this.distanceKm,
    this.companyDeliveryInPiasters,
    this.kind = RequestKind.other,
    this.paymentMethodId = 'cash',
    this.customerName = '',
    this.customerRating,
    this.customerRatings = 0,
  });

  final String id;
  final String description;
  final String pickupLabel;
  final GeoPoint pickup;
  final RequestStatus status;
  final DateTime createdAt;

  /// Set once an offer was accepted and the request became an order.
  final String? orderId;
  final String dropLabel;
  final GeoPoint? drop;

  /// For riders: the total they offered, if they did.
  final int? myOfferInPiasters;
  final int offerCount;

  /// For riders: the raise they added on the delivery, if any.
  final int? myExtraInPiasters;

  /// Road km from the pickup to the customer, when known.
  final double? distanceKm;

  /// The company's delivery fee for this request.
  final int? companyDeliveryInPiasters;

  final RequestKind kind;

  /// How the customer pays (a payment method id such as `cash`), chosen
  /// with the request.
  final String paymentMethodId;

  /// For riders: who asked, and how riders rated them (1-5, and how many
  /// times).
  final String customerName;
  final double? customerRating;
  final int customerRatings;

  /// InstaPay and Vodafone Cash: the customer transfers the total and gives
  /// the transfer's reference when accepting a price.
  bool get paysByTransfer =>
      paymentMethodId == 'instapay' || paymentMethodId == 'vodafone_cash';

  @override
  List<Object?> get props => [
    id,
    description,
    pickupLabel,
    pickup,
    status,
    createdAt,
    orderId,
    dropLabel,
    drop,
    myOfferInPiasters,
    offerCount,
    myExtraInPiasters,
    distanceKm,
    companyDeliveryInPiasters,
    kind,
    paymentMethodId,
    customerName,
    customerRating,
    customerRatings,
  ];
}

/// A rider's price for a request: the items, the company's delivery fee and
/// the rider's raise on it, if any.
final class RequestOffer extends Equatable {
  const RequestOffer({
    required this.id,
    required this.riderName,
    required this.itemsInPiasters,
    required this.deliveryInPiasters,
    required this.note,
    this.extraInPiasters = 0,
  });

  final String id;
  final String riderName;
  final int itemsInPiasters;
  final int deliveryInPiasters;
  final String note;

  /// The rider's raise on the delivery; accepting the offer approves it.
  final int extraInPiasters;

  int get totalInPiasters =>
      itemsInPiasters + deliveryInPiasters + extraInPiasters;

  @override
  List<Object?> get props => [
    id,
    riderName,
    itemsInPiasters,
    deliveryInPiasters,
    note,
    extraInPiasters,
  ];
}
