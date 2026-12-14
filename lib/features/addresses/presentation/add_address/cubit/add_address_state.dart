import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/features/addresses/domain/entities/place.dart';

/// Alexandria, where the map opens until the device location is known.
const GeoPoint defaultMapCenter = GeoPoint(31.2001, 29.9187);

/// What the add address screen shows, and why it might be busy or failed.
final class AddAddressState extends Equatable {
  const AddAddressState({
    this.point = defaultMapCenter,
    this.street = '',
    this.city = '',
    this.type = AddressType.home,
    this.isLocating = false,
    this.isResolving = false,
    this.isSaving = false,
    this.suggestions = const [],
    this.locationFailure,
    this.failure,
    this.saved,
    this.moveToken = 0,
  });

  /// The point under the map pin.
  final GeoPoint point;
  final String street;
  final String city;
  final AddressType type;

  /// Reading the device location.
  final bool isLocating;

  /// Looking up the street and city at [point].
  final bool isResolving;
  final bool isSaving;
  final List<Place> suggestions;

  /// Why the device location could not be read, when it could not.
  final LocationFailure? locationFailure;

  /// The last lookup or save error.
  final Failure? failure;

  /// Set once the address is saved; the screen then closes.
  final Address? saved;

  /// Grows each time the cubit moves the map itself (locate me, a chosen
  /// suggestion), so the map knows to jump to [point] and not echo the user's
  /// own dragging.
  final int moveToken;

  /// A slow address lookup never blocks saving: what the user typed or what
  /// was found so far is enough.
  bool get canSave => !isSaving && street.trim().isNotEmpty;

  AddAddressState copyWith({
    GeoPoint? point,
    String? street,
    String? city,
    AddressType? type,
    bool? isLocating,
    bool? isResolving,
    bool? isSaving,
    List<Place>? suggestions,
    LocationFailure? Function()? locationFailure,
    Failure? Function()? failure,
    Address? saved,
    int? moveToken,
  }) => AddAddressState(
    point: point ?? this.point,
    street: street ?? this.street,
    city: city ?? this.city,
    type: type ?? this.type,
    isLocating: isLocating ?? this.isLocating,
    isResolving: isResolving ?? this.isResolving,
    isSaving: isSaving ?? this.isSaving,
    suggestions: suggestions ?? this.suggestions,
    locationFailure: locationFailure == null
        ? this.locationFailure
        : locationFailure(),
    failure: failure == null ? this.failure : failure(),
    saved: saved ?? this.saved,
    moveToken: moveToken ?? this.moveToken,
  );

  @override
  List<Object?> get props => [
    point,
    street,
    city,
    type,
    isLocating,
    isResolving,
    isSaving,
    suggestions,
    locationFailure,
    failure,
    saved,
    moveToken,
  ];
}
