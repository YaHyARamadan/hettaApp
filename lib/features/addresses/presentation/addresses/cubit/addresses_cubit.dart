import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/data/addresses_service.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_state.dart';

/// ViewModel for the addresses screen: the list, and the two things that can
/// be done to an address in it.
final class AddressesCubit extends Cubit<AddressesState> {
  AddressesCubit() : super(const AddressesLoading());

  final AddressesService _service = AddressesService();

  Future<void> load(String languageCode) async {
    emit(const AddressesLoading());
    await _fetch(languageCode);
  }

  /// Makes [address] the default one, then shows the list again.
  Future<void> makeDefault(Address address, String languageCode) async {
    try {
      await _service.setDefaultAddress(address.id);
      if (isClosed) return;
      await _fetch(languageCode);
    } catch (error) {
      if (isClosed) return;
      emit(AddressesError(toFailure(error)));
    }
  }

  /// Removes [address], then shows the list again.
  Future<void> remove(Address address, String languageCode) async {
    try {
      await _service.deleteAddress(address.id);
      if (isClosed) return;
      await _fetch(languageCode);
    } catch (error) {
      if (isClosed) return;
      emit(AddressesError(toFailure(error)));
    }
  }

  Future<void> _fetch(String languageCode) async {
    try {
      final List<Address> addresses = await _service.getAddresses(
        languageCode: languageCode,
      );
      if (isClosed) return;
      emit(AddressesLoaded(addresses));
    } catch (error) {
      if (isClosed) return;
      emit(AddressesError(toFailure(error)));
    }
  }
}
