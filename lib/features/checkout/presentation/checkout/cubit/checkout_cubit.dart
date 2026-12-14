import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:hetta/features/checkout/domain/entities/place_order_request.dart';
import 'package:hetta/features/checkout/domain/usecases/get_delivery_quote_usecase.dart';
import 'package:hetta/features/checkout/domain/usecases/place_order_usecase.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_state.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/domain/usecases/payment_usecases.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

/// ViewModel for checkout: delivery address, payment method and placing the
/// order. The cart's lines come from CartCubit through the screen.
final class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(
    this._getAddresses,
    this._getMethods,
    this._getPreferredMethod,
    this._placeOrder,
    this._quote,
  ) : super(const CheckoutLoading());

  final GetAddressesUseCase _getAddresses;
  final GetPaymentMethodsUseCase _getMethods;
  final GetPreferredPaymentMethodUseCase _getPreferredMethod;
  final PlaceOrderUseCase _placeOrder;
  final GetDeliveryQuoteUseCase _quote;

  int _subtotal = 0;
  String? _storeId;
  int _quoteRun = 0;

  /// The cart this checkout is for; the delivery is priced again when it
  /// changes.
  void setCart({required int subtotalInPiasters, String? storeId}) {
    if (_subtotal == subtotalInPiasters && _storeId == storeId) return;
    _subtotal = subtotalInPiasters;
    _storeId = storeId;
    _requote();
  }

  /// Asks the server for the delivery price of the current choice. Only the
  /// latest answer counts when the customer changes their mind quickly.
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
    final result = await _quote(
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
        result.fold(
          (_) => ready.copyWith(clearQuote: true, isQuoting: false),
          (quote) => ready.copyWith(
            quote: quote,
            clearQuote: quote == null,
            isQuoting: false,
          ),
        ),
      );
    }
  }

  Future<void> load(String languageCode) async {
    emit(const CheckoutLoading());
    final results = await (
      _getAddresses(languageCode: languageCode),
      _getMethods(),
    ).wait;
    if (isClosed) return;

    final (addressesResult, methodsResult) = results;
    final failure =
        addressesResult.getLeft().toNullable() ??
        methodsResult.getLeft().toNullable();
    if (failure != null) {
      emit(CheckoutLoadError(failure));
      return;
    }
    final List<Address> addresses = addressesResult.getOrElse((_) => []);
    final List<PaymentMethod> methods = methodsResult.getOrElse((_) => []);
    final String? preferred = _getPreferredMethod();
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

  /// Reloads the addresses after the user added one, and selects
  /// [selectId] (the new one) when given.
  Future<void> reloadAddresses(String languageCode, {String? selectId}) async {
    final result = await _getAddresses(languageCode: languageCode);
    if (isClosed) return;
    if (state case final CheckoutReady ready) {
      result.fold((_) {}, (List<Address> addresses) {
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
      });
      await _requote();
    }
  }

  /// Sets (or with null clears) the shop to buy the order from.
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
    final result = await _placeOrder(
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
    result.fold(
      (failure) => emit(current.copyWith(placeFailure: failure)),
      (orderId) => emit(current.copyWith(placedOrderId: orderId)),
    );
  }
}
