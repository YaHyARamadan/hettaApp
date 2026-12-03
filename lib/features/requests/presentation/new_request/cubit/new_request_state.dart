import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

final class NewRequestState extends Equatable {
  const NewRequestState({
    this.addresses = const [],
    this.addressId,
    this.pickup,
    this.placeId,
    this.isSending = false,
    this.sent = false,
    this.failure,
  });

  final List<Address> addresses;
  final String? addressId;
  final PickupPoint? pickup;
  final String? placeId;
  final bool isSending;
  final bool sent;
  final Failure? failure;

  NewRequestState copyWith({
    List<Address>? addresses,
    String? addressId,
    PickupPoint? pickup,
    String? placeId,
    bool clearPlace = false,
    bool? isSending,
    bool? sent,
    Failure? failure,
  }) => NewRequestState(
    addresses: addresses ?? this.addresses,
    addressId: addressId ?? this.addressId,
    pickup: pickup ?? this.pickup,
    placeId: clearPlace ? null : placeId ?? this.placeId,
    isSending: isSending ?? this.isSending,
    sent: sent ?? this.sent,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    addresses,
    addressId,
    pickup,
    placeId,
    isSending,
    sent,
    failure,
  ];
}
