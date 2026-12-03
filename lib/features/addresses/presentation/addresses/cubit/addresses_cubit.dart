import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/addresses/domain/usecases/manage_address_usecases.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_state.dart';

/// ViewModel for the addresses screen: the list, and the two things that can
/// be done to an address in it.
final class AddressesCubit extends Cubit<AddressesState> {
  AddressesCubit(this._getAddresses, this._setDefault, this._delete)
    : super(const AddressesLoading());

  final GetAddressesUseCase _getAddresses;
  final SetDefaultAddressUseCase _setDefault;
  final DeleteAddressUseCase _delete;

  Future<void> load(String languageCode) async {
    emit(const AddressesLoading());
    await _fetch(languageCode);
  }

  /// Makes [address] the default one, then shows the list again.
  Future<void> makeDefault(Address address, String languageCode) async {
    final result = await _setDefault(address.id);
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(AddressesError(failure)),
      (_) => _fetch(languageCode),
    );
  }

  /// Removes [address], then shows the list again.
  Future<void> remove(Address address, String languageCode) async {
    final result = await _delete(address.id);
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(AddressesError(failure)),
      (_) => _fetch(languageCode),
    );
  }

  Future<void> _fetch(String languageCode) async {
    final result = await _getAddresses(languageCode: languageCode);
    if (isClosed) return;
    result.fold(
      (failure) => emit(AddressesError(failure)),
      (addresses) => emit(AddressesLoaded(addresses)),
    );
  }
}
