import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

final class NewRequestState extends Equatable {
  const NewRequestState({
    this.addresses = const [],
    this.addressId,
    this.pickup,
    this.pickupAddressId,
    this.placeId,
    this.kind,
    this.methods = const [],
    this.methodId,
    this.showIntro = false,
    this.isSending = false,
    this.orderId,
    this.deliveryFeeInPiasters,
    this.failure,
  });

  final List<Address> addresses;

  /// Where it goes: one of [addresses].
  final String? addressId;

  /// Where it is bought or picked up.
  final PickupPoint? pickup;

  /// Set when [pickup] is one of the customer's own addresses.
  final String? pickupAddressId;

  /// Set when [pickup] is a partner place.
  final String? placeId;
  final RequestKind? kind;
  final List<PaymentMethod> methods;
  final String? methodId;

  /// True on the first visit: the screen explains how it works once.
  final bool showIntro;
  final bool isSending;

  /// The order it became, once placed.
  final String? orderId;

  /// What delivery costs from [pickup] to the drop-off, priced like every
  /// order; null until both are known.
  final int? deliveryFeeInPiasters;
  final Failure? failure;

  bool get sent => orderId != null;

  Address? get dropAddress =>
      addresses.where((a) => a.id == addressId).firstOrNull;

  /// The saved addresses that can be a pickup: they need a map point.
  List<Address> get pickupAddresses =>
      addresses.where((a) => a.point != null).toList();

  NewRequestState copyWith({
    List<Address>? addresses,
    String? addressId,
    PickupPoint? pickup,
    String? pickupAddressId,
    String? placeId,
    bool clearPlace = false,
    RequestKind? kind,
    List<PaymentMethod>? methods,
    String? methodId,
    bool? showIntro,
    bool? isSending,
    String? orderId,
    int? deliveryFeeInPiasters,
    bool clearFee = false,
    Failure? failure,
  }) => NewRequestState(
    addresses: addresses ?? this.addresses,
    addressId: addressId ?? this.addressId,
    pickup: pickup ?? this.pickup,
    pickupAddressId: clearPlace
        ? pickupAddressId
        : pickupAddressId ?? this.pickupAddressId,
    placeId: clearPlace ? null : placeId ?? this.placeId,
    kind: kind ?? this.kind,
    methods: methods ?? this.methods,
    methodId: methodId ?? this.methodId,
    showIntro: showIntro ?? this.showIntro,
    isSending: isSending ?? this.isSending,
    orderId: orderId ?? this.orderId,
    deliveryFeeInPiasters: clearFee
        ? null
        : deliveryFeeInPiasters ?? this.deliveryFeeInPiasters,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    addresses,
    addressId,
    pickup,
    pickupAddressId,
    placeId,
    kind,
    methods,
    methodId,
    showIntro,
    isSending,
    orderId,
    deliveryFeeInPiasters,
    failure,
  ];
}
