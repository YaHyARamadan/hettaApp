import 'package:equatable/equatable.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

/// A new "order anything" request as the customer wrote it: what they want,
/// where it is bought or picked up, where it goes and how they pay.
final class RequestDraft extends Equatable {
  const RequestDraft({
    required this.description,
    required this.kind,
    required this.pickup,
    required this.addressId,
    required this.paymentMethodId,
    this.placeId,
  });

  final String description;
  final RequestKind kind;
  final PickupPoint pickup;

  /// The saved address it is delivered to.
  final String addressId;
  final String paymentMethodId;

  /// The partner place it is bought from, when started from one.
  final String? placeId;

  @override
  List<Object?> get props => [
    description,
    kind,
    pickup,
    addressId,
    paymentMethodId,
    placeId,
  ];
}
