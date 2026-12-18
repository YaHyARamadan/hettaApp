import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/data/addresses_service.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/checkout/data/checkout_service.dart';
import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:hetta/features/checkout/domain/entities/place_order_request.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_state.dart';
import 'package:hetta/features/payment/data/payment_service.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

/// ViewModel for checkout: delivery address, payment method and placing the
/// order. The cart's lines come from CartCubit through the screen.
final class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit() : super(const CheckoutLoading());

  final AddressesService _addresses = AddressesService();
  final PaymentService _payment = PaymentService();
  final CheckoutService _checkout = CheckoutService();

  int _subtotal = 0;
  String? _storeId;
  int _quoteRun = 0;

  void setCart({required int subtotalInPiasters, String? storeId}) {
    if (_subtotal == subtotalInPiasters && _storeId == storeId) return;
    _subtotal = subtotalInPiasters;
    _storeId = storeId;
    _requote();
  }

  Future<void> _requote() async {
    final CheckoutState current = state;
    if (current is! CheckoutReady) return;
    final String? addressId = current.selectedAddressId;
    if (addressId == null) {
      emit(current.copyWith(clearQuote: true, isQuoting: false));
      return;
    }
    final int run = ++_quoteRun;
    emit(current.copyWith(isQuoting: true));
    try {
      final DeliveryQuote? quote = await _checkout.quoteDelivery(
        DeliveryQuoteRequest(
          addressId: addressId,
          subtotalInPiasters: _subtotal,
          storeId: _storeId,
          pickupLatitude: current.pickup?.point.latitude,
          pickupLongitude: current.pickup?.point.longitude,
        ),
      );
      if (isClosed || run != _quoteRun) return;
      if (state case final CheckoutReady ready) {
        emit(
          ready.copyWith(
            quote: quote,
            clearQuote: quote == null,
            isQuoting: false,
          ),
        );
      }
    } catch (_) {
      if (isClosed || run != _quoteRun) return;
      if (state case final CheckoutReady ready) {
        emit(ready.copyWith(clearQuote: true, isQuoting: false));
      }
    }
  }

  Future<void> load(String languageCode) async {
    emit(const CheckoutLoading());
    try {
      final (List<Address> addresses, List<PaymentMethod> methods) = await (
        _addresses.getAddresses(languageCode: languageCode),
        _payment.getPaymentMethods(),
      ).wait;
      if (isClosed) return;
      final String? preferred = _payment.preferredMethodId();
      emit(
        CheckoutReady(
          addresses: addresses,
          methods: methods,
          selectedAddressId:
              (addresses.where((a) => a.isDefault).firstOrNull ??
                      addresses.firstOrNull)
                  ?.id,
          selectedMethodId: methods.any((m) => m.id == preferred)
              ? preferred
              : methods.firstOrNull?.id,
        ),
      );
      await _requote();
    } catch (error) {
      if (isClosed) return;
      emit(CheckoutLoadError(toFailure(error)));
    }
  }

  void selectAddress(String addressId) {
    if (state case final CheckoutReady ready when !ready.isPlacing) {
      emit(ready.copyWith(selectedAddressId: addressId));
      _requote();
    }
  }

  void selectMethod(String methodId) {
    if (state case final CheckoutReady ready when !ready.isPlacing) {
      emit(ready.copyWith(selectedMethodId: methodId));
    }
  }

  void setPaymentReference(String reference) {
    if (state case final CheckoutReady ready when !ready.isPlacing) {
      emit(ready.copyWith(paymentReference: reference));
    }
  }

  Future<void> reloadAddresses(String languageCode, {String? selectId}) async {
    try {
      final List<Address> addresses = await _addresses.getAddresses(
        languageCode: languageCode,
      );
      if (isClosed) return;
      if (state case final CheckoutReady ready) {
        final bool known = addresses.any((a) => a.id == selectId);
        emit(
          ready.copyWith(
            addresses: addresses,
            selectedAddressId: known
                ? selectId
                : addresses.any((a) => a.id == ready.selectedAddressId)
                ? ready.selectedAddressId
                : (addresses.where((a) => a.isDefault).firstOrNull ??
                          addresses.firstOrNull)
                      ?.id,
          ),
        );
        await _requote();
      }
    } catch (_) {}
  }

  void setPickup(PickupPoint? pickup) {
    if (state case final CheckoutReady ready when !ready.isPlacing) {
      emit(ready.copyWith(pickup: pickup, clearPickup: pickup == null));
      _requote();
    }
  }

  void setUseCredit(bool value) {
    final CheckoutState current = state;
    if (current is CheckoutReady) emit(current.copyWith(useCredit: value));
  }

  Future<void> placeOrder(List<CartItem> items, {String? promoCode}) async {
    final CheckoutState current = state;
    if (current is! CheckoutReady || !current.canPlace || items.isEmpty) {
      return;
    }
    emit(current.copyWith(isPlacing: true));
    try {
      final String orderId = await _checkout.placeOrder(
        PlaceOrderRequest(
          items: items,
          addressId: current.selectedAddressId!,
          paymentMethodId: current.selectedMethodId!,
          promoCode: promoCode,
          pickup: current.pickup,
          paymentReference: (current.selectedMethod?.needsTransfer ?? false)
              ? current.paymentReference.trim()
              : null,
          useCredit: current.useCredit,
        ),
      );
      if (isClosed) return;
      emit(current.copyWith(placedOrderId: orderId));
    } catch (error) {
      if (isClosed) return;
      emit(current.copyWith(placeFailure: toFailure(error)));
    }
  }
}
