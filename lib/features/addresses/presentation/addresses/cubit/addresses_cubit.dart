import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_state.dart';

/// ViewModel for the addresses screen.
final class AddressesCubit extends Cubit<AddressesState> {
  AddressesCubit(this._getAddresses) : super(const AddressesLoading());

  final GetAddressesUseCase _getAddresses;

  Future<void> load(String languageCode) async {
    emit(const AddressesLoading());
    final result = await _getAddresses(languageCode: languageCode);
    if (isClosed) return;
    result.fold(
      (failure) => emit(AddressesError(failure)),
      (addresses) => emit(AddressesLoaded(addresses)),
    );
  }
}
