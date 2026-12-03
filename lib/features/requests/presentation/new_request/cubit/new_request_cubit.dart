import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/requests/domain/usecases/requests_usecases.dart';
import 'package:hetta/features/requests/presentation/new_request/cubit/new_request_state.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

/// ViewModel for writing an "order anything" request.
final class NewRequestCubit extends Cubit<NewRequestState> {
  NewRequestCubit(this._getAddresses, this._create)
    : super(const NewRequestState());

  final GetAddressesUseCase _getAddresses;
  final CreateRequestUseCase _create;

  Future<void> start(
    String languageCode, {
    PickupPoint? pickup,
    String? placeId,
  }) async {
    emit(state.copyWith(pickup: pickup, placeId: placeId));
    final result = await _getAddresses(languageCode: languageCode);
    if (isClosed) return;
    result.fold((failure) => emit(state.copyWith(failure: failure)), (list) {
      final Address? preferred =
          list.where((a) => a.isDefault).firstOrNull ?? list.firstOrNull;
      emit(state.copyWith(addresses: list, addressId: preferred?.id));
    });
  }

  void setAddress(String addressId) =>
      emit(state.copyWith(addressId: addressId));

  /// A point picked on the map replaces a partner place.
  void setPickup(PickupPoint pickup) =>
      emit(state.copyWith(pickup: pickup, clearPlace: true));

  Future<void> send(String description) async {
    if (state.isSending) return;
    emit(state.copyWith(isSending: true));
    final result = await _create(
      description: description,
      pickup: state.pickup,
      addressId: state.addressId,
      placeId: state.placeId,
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(isSending: false, failure: failure)),
      (_) => emit(state.copyWith(isSending: false, sent: true)),
    );
  }
}
