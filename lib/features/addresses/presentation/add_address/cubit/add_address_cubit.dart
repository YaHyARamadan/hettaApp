import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/geo_point.dart';
import 'package:hetta/features/addresses/domain/entities/new_address.dart';
import 'package:hetta/features/addresses/domain/entities/place.dart';
import 'package:hetta/features/addresses/domain/usecases/add_address_usecase.dart';
import 'package:hetta/features/addresses/domain/usecases/location_usecases.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_state.dart';

/// ViewModel for the add address screen: the pin position, the street and
/// city it points at, the place search and the save.
final class AddAddressCubit extends Cubit<AddAddressState> {
  AddAddressCubit(
    this._currentPoint,
    this._placeAt,
    this._searchPlaces,
    this._addAddress, {
    this.debounce = const Duration(milliseconds: 500),
  }) : super(const AddAddressState());

  final GetCurrentPointUseCase _currentPoint;
  final GetPlaceAtUseCase _placeAt;
  final SearchPlacesUseCase _searchPlaces;
  final AddAddressUseCase _addAddress;

  /// How long the pin or the search text must rest before a lookup.
  final Duration debounce;

  Timer? _resolveTimer;
  Timer? _searchTimer;

  /// Guards against a slow lookup overwriting a newer one.
  int _resolveId = 0;
  int _searchId = 0;

  /// Moves the map to the device location and reads its address.
  Future<void> locateMe(String languageCode) async {
    if (state.isLocating) return;
    emit(state.copyWith(isLocating: true, locationFailure: () => null));
    final result = await _currentPoint();
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          isLocating: false,
          locationFailure: () => failure is LocationFailure ? failure : null,
          failure: () => failure is LocationFailure ? null : failure,
        ),
      ),
      (point) async {
        emit(
          state.copyWith(
            isLocating: false,
            point: point,
            moveToken: state.moveToken + 1,
          ),
        );
        await _resolve(point, languageCode);
      },
    );
  }

  /// The user dragged the map: the pin now points at [point]. The address is
  /// looked up once the pin has rested.
  void pinMoved(GeoPoint point, String languageCode) {
    if (point == state.point) return;
    emit(state.copyWith(point: point, isResolving: true));
    _resolveTimer?.cancel();
    _resolveTimer = Timer(debounce, () => _resolve(point, languageCode));
  }

  /// The search text changed: suggestions follow once the typing rests.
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
      final result = await _searchPlaces(text, languageCode: languageCode);
      if (isClosed || id != _searchId) return;
      result.fold(
        (failure) => emit(state.copyWith(failure: () => failure)),
        (places) => emit(state.copyWith(suggestions: places)),
      );
    });
  }

  /// The user picked a suggestion: move the map and take its address.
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

  /// The user edited the street or city by hand.
  void textEdited({String? street, String? city}) =>
      emit(state.copyWith(street: street, city: city));

  Future<void> save(String label) async {
    if (!state.canSave) return;
    emit(state.copyWith(isSaving: true, failure: () => null));
    final result = await _addAddress(
      NewAddress(
        type: state.type,
        label: label,
        street: state.street.trim(),
        city: state.city.trim(),
        point: state.point,
      ),
    );
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(state.copyWith(isSaving: false, failure: () => failure)),
      (Address address) =>
          emit(state.copyWith(isSaving: false, saved: address)),
    );
  }

  Future<void> _resolve(GeoPoint point, String languageCode) async {
    final int id = ++_resolveId;
    emit(state.copyWith(isResolving: true));
    final result = await _placeAt(point, languageCode: languageCode);
    if (isClosed || id != _resolveId) return;
    result.fold(
      (failure) =>
          emit(state.copyWith(isResolving: false, failure: () => failure)),
      (place) => emit(
        state.copyWith(
          isResolving: false,
          street: place.street,
          city: place.city,
          failure: () => null,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _resolveTimer?.cancel();
    _searchTimer?.cancel();
    return super.close();
  }
}
