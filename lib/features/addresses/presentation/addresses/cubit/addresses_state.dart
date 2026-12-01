import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';

sealed class AddressesState extends Equatable {
  const AddressesState();

  @override
  List<Object?> get props => [];
}

final class AddressesLoading extends AddressesState {
  const AddressesLoading();
}

final class AddressesLoaded extends AddressesState {
  const AddressesLoaded(this.addresses);

  final List<Address> addresses;

  @override
  List<Object?> get props => [addresses];
}

final class AddressesError extends AddressesState {
  const AddressesError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
