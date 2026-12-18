import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/data/addresses_service.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/new_address.dart';
import 'package:hetta/features/addresses/domain/entities/place.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_state.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// ViewModel for the add address screen: the pin position, the street and
/// city it points at, the place search and the save.
final class AddAddressCubit extends Cubit<AddAddressState> {
  AddAddressCubit({this.debounce = const Duration(milliseconds: 500)})
    : super(const AddAddressState());

  final AddressesService _service = AddressesService();
  final Duration debounce;

  Timer? _resolveTimer;
  Timer? _searchTimer;

  int _resolveId = 0;
  int _searchId = 0;

  Future<void> locateMe(String languageCode) async {
    if (state.isLocating) return;
    emit(state.copyWith(isLocating: true, locationFailure: () => null));
    try {
      final GeoPoint point = await _service.currentPoint();
      if (isClosed) return;
      emit(
        state.copyWith(
          isLocating: false,
          point: point,
          moveToken: state.moveToken + 1,
        ),
      );
      await _resolve(point, languageCode);
    } catch (error) {
      if (isClosed) return;
      final Failure failure = toFailure(error);
      emit(
        state.copyWith(
          isLocating: false,
          locationFailure: () => failure is LocationFailure ? failure : null,
          failure: () => failure is LocationFailure ? null : failure,
        ),
      );
    }
  }

  void pinMoved(GeoPoint point, String languageCode) {
    if (point == state.point) return;
    emit(state.copyWith(point: point, isResolving: true));
    _resolveTimer?.cancel();
    _resolveTimer = Timer(debounce, () => _resolve(point, languageCode));
  }

  void searchChanged(String query, String languageCode) {
    _searchTimer?.cancel();
    final String text = query.trim();
    if (text.length < 3) {
      _searchId++;
      if (state.suggestions.isNotEmpty) {
        emit(state.copyWith(suggestions: const []));
      }
      return;
    }
    _searchTimer = Timer(debounce, () async {
      final int id = ++_searchId;
      try {
        final List<Place> places = await _service.searchPlaces(
          text,
          languageCode: languageCode,
        );
        if (isClosed || id != _searchId) return;
        emit(state.copyWith(suggestions: places));
      } catch (error) {
        if (isClosed || id != _searchId) return;
        emit(state.copyWith(failure: () => toFailure(error)));
      }
    });
  }

  void suggestionChosen(Place place) {
    _resolveTimer?.cancel();
    _resolveId++;
    emit(
      state.copyWith(
        point: place.point,
        street: place.street,
        city: place.city,
        isResolving: false,
        suggestions: const [],
        moveToken: state.moveToken + 1,
        failure: () => null,
      ),
    );
  }

  void typeChanged(AddressType type) => emit(state.copyWith(type: type));

  void textEdited({String? street, String? city}) =>
      emit(state.copyWith(street: street, city: city));

  Future<void> save(String label) async {
    if (!state.canSave) return;
    emit(state.copyWith(isSaving: true, failure: () => null));
    try {
      final Address address = await _service.addAddress(
        NewAddress(
          type: state.type,
          label: label,
          street: state.street.trim(),
          city: state.city.trim(),
          point: state.point,
        ),
      );
      if (isClosed) return;
      emit(state.copyWith(isSaving: false, saved: address));
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(isSaving: false, failure: () => toFailure(error)));
    }
  }

  Future<void> _resolve(GeoPoint point, String languageCode) async {
    final int id = ++_resolveId;
    emit(state.copyWith(isResolving: true));
    try {
      final Place place = await _service.placeAt(
        point,
        languageCode: languageCode,
      );
      if (isClosed || id != _resolveId) return;
      emit(
        state.copyWith(
          isResolving: false,
          street: place.street,
          city: place.city,
          failure: () => null,
        ),
      );
    } catch (error) {
      if (isClosed || id != _resolveId) return;
      emit(state.copyWith(isResolving: false, failure: () => toFailure(error)));
    }
  }

  @override
  Future<void> close() {
    _resolveTimer?.cancel();
    _searchTimer?.cancel();
    return super.close();
  }
}
