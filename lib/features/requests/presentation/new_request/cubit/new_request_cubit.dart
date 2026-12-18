import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/data/addresses_service.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/checkout/data/checkout_service.dart';
import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:hetta/features/payment/data/payment_service.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/requests/data/requests_service.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/new_request/cubit/new_request_state.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

/// ViewModel for a private order ("order anything").
final class NewRequestCubit extends Cubit<NewRequestState> {
  NewRequestCubit() : super(const NewRequestState());

  final AddressesService _addresses = AddressesService();
  final PaymentService _payment = PaymentService();
  final CheckoutService _checkout = CheckoutService();
  final RequestsService _requests = RequestsService();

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
        showIntro: _requests.shouldShowIntro(),
      ),
    );
    try {
      final List<Address> addresses = await _addresses.getAddresses(
        languageCode: languageCode,
      );
      if (!isClosed) _takeAddresses(addresses);
    } catch (error) {
      if (!isClosed) emit(state.copyWith(failure: toFailure(error)));
    }
    try {
      final List<PaymentMethod> all = await _payment.getPaymentMethods();
      if (isClosed) return;
      final List<PaymentMethod> list = [
        for (final PaymentMethod m in all)
          if (m.type == PaymentMethodType.cash) m,
      ];
      final String? preferred = _payment.preferredMethodId();
      final PaymentMethod? pick =
          list.where((m) => m.id == preferred).firstOrNull ?? list.firstOrNull;
      emit(state.copyWith(methods: list, methodId: pick?.id));
    } catch (error) {
      if (!isClosed) emit(state.copyWith(failure: toFailure(error)));
    }
  }

  Future<void> reloadAddresses(String languageCode, {String? selectId}) async {
    try {
      final List<Address> addresses = await _addresses.getAddresses(
        languageCode: languageCode,
      );
      if (!isClosed) _takeAddresses(addresses, selectId: selectId);
    } catch (error) {
      if (!isClosed) emit(state.copyWith(failure: toFailure(error)));
    }
  }

  void _takeAddresses(List<Address> list, {String? selectId}) {
    final Address? preferred =
        list.where((a) => a.id == selectId).firstOrNull ??
        list.where((a) => a.id == state.addressId).firstOrNull ??
        list.where((a) => a.isDefault).firstOrNull ??
        list.firstOrNull;
    emit(state.copyWith(addresses: list, addressId: preferred?.id));
    _requote();
  }

  Future<void> _requote() async {
    final String? addressId = state.addressId;
    final PickupPoint? pickup = state.pickup;
    if (addressId == null || pickup == null) return;
    try {
      final DeliveryQuote? priced = await _checkout.quoteDelivery(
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
      emit(
        priced == null
            ? state.copyWith(clearFee: true)
            : state.copyWith(deliveryFeeInPiasters: priced.feeInPiasters),
      );
    } catch (_) {
      if (!isClosed) emit(state.copyWith(clearFee: true));
    }
  }

  Future<void> introShown() async {
    emit(state.copyWith(showIntro: false));
    await _requests.markIntroSeen();
  }

  void setKind(RequestKind kind) => emit(state.copyWith(kind: kind));

  void setPaymentMethod(String methodId) =>
      emit(state.copyWith(methodId: methodId));

  void setAddress(String addressId) {
    emit(state.copyWith(addressId: addressId, clearFee: true));
    _requote();
  }

  void setPickup(PickupPoint pickup) {
    emit(state.copyWith(pickup: pickup, clearPlace: true, clearFee: true));
    _requote();
  }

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
    try {
      final String orderId = await _requests.create(
        description: description,
        kind: state.kind,
        pickup: state.pickup,
        addressId: state.addressId,
        paymentMethodId: state.methodId,
        placeId: state.placeId,
      );
      if (isClosed) return;
      emit(state.copyWith(isSending: false, orderId: orderId));
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(isSending: false, failure: toFailure(error)));
    }
  }
}
