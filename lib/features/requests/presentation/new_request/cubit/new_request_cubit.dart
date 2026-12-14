import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:hetta/features/checkout/domain/usecases/get_delivery_quote_usecase.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/domain/usecases/payment_usecases.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/usecases/requests_usecases.dart';
import 'package:hetta/features/requests/presentation/new_request/cubit/new_request_state.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

/// ViewModel for a private order ("order anything"): the errand's kind,
/// what is wanted, from where, to where, how it is paid and what delivery
/// costs. Placing it makes an order like any other.
final class NewRequestCubit extends Cubit<NewRequestState> {
  NewRequestCubit(
    this._getAddresses,
    this._getMethods,
    this._preferredMethod,
    this._shouldShowIntro,
    this._markIntroSeen,
    this._create, [
    this._quote,
  ]) : super(const NewRequestState());

  final GetAddressesUseCase _getAddresses;
  final GetPaymentMethodsUseCase _getMethods;
  final GetPreferredPaymentMethodUseCase _preferredMethod;
  final ShouldShowRequestIntroUseCase _shouldShowIntro;
  final MarkRequestIntroSeenUseCase _markIntroSeen;
  final CreateRequestUseCase _create;
  final GetDeliveryQuoteUseCase? _quote;

  /// Started from a partner place, the request is bought there and is a
  /// restaurant order unless [kind] says otherwise.
  Future<void> start(
    String languageCode, {
    PickupPoint? pickup,
    String? placeId,
    RequestKind? kind,
  }) async {
    emit(
      state.copyWith(
        pickup: pickup,
        placeId: placeId,
        kind: kind ?? (placeId == null ? null : RequestKind.restaurant),
        showIntro: _shouldShowIntro(),
      ),
    );
    final (addresses, methods) = await (
      _getAddresses(languageCode: languageCode),
      _getMethods(),
    ).wait;
    if (isClosed) return;
    _takeAddresses(addresses);
    methods.fold((failure) => emit(state.copyWith(failure: failure)), (all) {
      // The rider pays the shop up front and collects it at the door, so a
      // private order is paid in cash (the database checks it as well).
      final List<PaymentMethod> list = [
        for (final PaymentMethod m in all)
          if (m.type == PaymentMethodType.cash) m,
      ];
      final String? preferred = _preferredMethod();
      final PaymentMethod? pick =
          list.where((m) => m.id == preferred).firstOrNull ?? list.firstOrNull;
      emit(state.copyWith(methods: list, methodId: pick?.id));
    });
  }

  /// After a new address was saved on the map: list it and deliver there.
  Future<void> reloadAddresses(String languageCode, {String? selectId}) async {
    final result = await _getAddresses(languageCode: languageCode);
    if (isClosed) return;
    _takeAddresses(result, selectId: selectId);
  }

  void _takeAddresses(
    Either<Failure, List<Address>> result, {
    String? selectId,
  }) =>
      result.fold((failure) => emit(state.copyWith(failure: failure)), (list) {
        final Address? preferred =
            list.where((a) => a.id == selectId).firstOrNull ??
            list.where((a) => a.id == state.addressId).firstOrNull ??
            list.where((a) => a.isDefault).firstOrNull ??
            list.firstOrNull;
        emit(state.copyWith(addresses: list, addressId: preferred?.id));
        _requote();
      });

  /// Prices the delivery of a private order, from the pickup to the
  /// drop-off (a little above a plain delivery, since the rider shops);
  /// the items are priced once the rider buys them.
  Future<void> _requote() async {
    final GetDeliveryQuoteUseCase? quote = _quote;
    final String? addressId = state.addressId;
    final PickupPoint? pickup = state.pickup;
    if (quote == null || addressId == null || pickup == null) return;
    final result = await quote(
      DeliveryQuoteRequest(
        addressId: addressId,
        subtotalInPiasters: 0,
        pickupLatitude: pickup.point.latitude,
        pickupLongitude: pickup.point.longitude,
        isPrivate: true,
      ),
    );
    if (isClosed || addressId != state.addressId || pickup != state.pickup) {
      return;
    }
    // Without a price the row stays hidden; placing still works.
    final DeliveryQuote? priced = result.getRight().toNullable();
    emit(
      priced == null
          ? state.copyWith(clearFee: true)
          : state.copyWith(deliveryFeeInPiasters: priced.feeInPiasters),
    );
  }

  /// The explainer was shown; it does not open by itself again.
  Future<void> introShown() async {
    emit(state.copyWith(showIntro: false));
    await _markIntroSeen();
  }

  void setKind(RequestKind kind) => emit(state.copyWith(kind: kind));

  void setPaymentMethod(String methodId) =>
      emit(state.copyWith(methodId: methodId));

  void setAddress(String addressId) {
    emit(state.copyWith(addressId: addressId, clearFee: true));
    _requote();
  }

  /// A point picked on the map replaces a partner place.
  void setPickup(PickupPoint pickup) {
    emit(state.copyWith(pickup: pickup, clearPlace: true, clearFee: true));
    _requote();
  }

  /// One of the customer's own addresses as the pickup (a parcel from home).
  void setPickupAddress(Address address) {
    final GeoPoint? point = address.point;
    if (point == null) return;
    emit(
      state.copyWith(
        pickup: PickupPoint(
          point: point,
          label: '${address.label} · ${address.street}',
        ),
        pickupAddressId: address.id,
        clearPlace: true,
        clearFee: true,
      ),
    );
    _requote();
  }

  Future<void> send(String description) async {
    if (state.isSending) return;
    emit(state.copyWith(isSending: true));
    final result = await _create(
      description: description,
      kind: state.kind,
      pickup: state.pickup,
      addressId: state.addressId,
      paymentMethodId: state.methodId,
      placeId: state.placeId,
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(isSending: false, failure: failure)),
      (orderId) => emit(state.copyWith(isSending: false, orderId: orderId)),
    );
  }
}
