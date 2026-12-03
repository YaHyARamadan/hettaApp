import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

enum RequestStatus {
  open,
  accepted,
  cancelled;

  static RequestStatus parse(Object? value) =>
      RequestStatus.values.asNameMap()['$value'] ?? RequestStatus.open;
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
  ];
}

/// A rider's price for a request: the items and the delivery.
final class RequestOffer extends Equatable {
  const RequestOffer({
    required this.id,
    required this.riderName,
    required this.itemsInPiasters,
    required this.deliveryInPiasters,
    required this.note,
  });

  final String id;
  final String riderName;
  final int itemsInPiasters;
  final int deliveryInPiasters;
  final String note;

  int get totalInPiasters => itemsInPiasters + deliveryInPiasters;

  @override
  List<Object?> get props => [
    id,
    riderName,
    itemsInPiasters,
    deliveryInPiasters,
    note,
  ];
}
