import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

sealed class CheckoutState extends Equatable {
  const CheckoutState();

  @override
  List<Object?> get props => [];
}

final class CheckoutLoading extends CheckoutState {
  const CheckoutLoading();
}

final class CheckoutLoadError extends CheckoutState {
  const CheckoutLoadError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// The form: addresses and methods to choose from, and the order's progress.
/// [placedOrderId] is set once the order was placed.
final class CheckoutReady extends CheckoutState {
  const CheckoutReady({
    required this.addresses,
    required this.methods,
    required this.selectedAddressId,
    required this.selectedMethodId,
    this.isPlacing = false,
    this.placedOrderId,
    this.placeFailure,
    this.pickup,
    this.paymentReference = '',
    this.quote,
    this.isQuoting = false,
    this.useCredit = false,
  });

  final List<Address> addresses;
  final List<PaymentMethod> methods;
  final String? selectedAddressId;
  final String? selectedMethodId;
  final bool isPlacing;
  final String? placedOrderId;
  final Failure? placeFailure;

  /// A shop the customer wants the order bought from, if they chose one.
  final PickupPoint? pickup;

  /// For InstaPay and Vodafone Cash: the transfer number or the phone the
  /// money was sent from.
  final String paymentReference;

  /// The server's delivery price for the chosen address and pickup.
  final DeliveryQuote? quote;
  final bool isQuoting;

  /// Pay what the customer's Hetta credit covers.
  final bool useCredit;

  Address? get selectedAddress =>
      addresses.where((a) => a.id == selectedAddressId).firstOrNull;

  PaymentMethod? get selectedMethod =>
      methods.where((m) => m.id == selectedMethodId).firstOrNull;

  /// A transfer method still waiting for its details.
  bool get needsReference =>
      (selectedMethod?.needsTransfer ?? false) &&
      paymentReference.trim().length < 4;

  bool get canPlace =>
      selectedAddress != null &&
      selectedMethod != null &&
      !needsReference &&
      !isQuoting &&
      !isPlacing;

  CheckoutReady copyWith({
    List<Address>? addresses,
    String? selectedAddressId,
    String? selectedMethodId,
    bool? isPlacing,
    String? placedOrderId,
    Failure? placeFailure,
    PickupPoint? pickup,
    bool clearPickup = false,
    String? paymentReference,
    DeliveryQuote? quote,
    bool clearQuote = false,
    bool? isQuoting,
    bool? useCredit,
  }) => CheckoutReady(
    addresses: addresses ?? this.addresses,
    methods: methods,
    selectedAddressId: selectedAddressId ?? this.selectedAddressId,
    selectedMethodId: selectedMethodId ?? this.selectedMethodId,
    isPlacing: isPlacing ?? this.isPlacing,
    placedOrderId: placedOrderId,
    placeFailure: placeFailure,
    pickup: clearPickup ? null : pickup ?? this.pickup,
    paymentReference: paymentReference ?? this.paymentReference,
    quote: clearQuote ? null : quote ?? this.quote,
    isQuoting: isQuoting ?? this.isQuoting,
    useCredit: useCredit ?? this.useCredit,
  );

  @override
  List<Object?> get props => [
    addresses,
    methods,
    selectedAddressId,
    selectedMethodId,
    isPlacing,
    placedOrderId,
    placeFailure,
    pickup,
    paymentReference,
    quote,
    isQuoting,
    useCredit,
  ];
}
