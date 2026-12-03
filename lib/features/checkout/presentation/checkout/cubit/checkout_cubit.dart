import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/checkout/domain/entities/place_order_request.dart';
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
  ) : super(const CheckoutLoading());

  final GetAddressesUseCase _getAddresses;
  final GetPaymentMethodsUseCase _getMethods;
  final GetPreferredPaymentMethodUseCase _getPreferredMethod;
  final PlaceOrderUseCase _placeOrder;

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
  }

  void selectAddress(String addressId) {
    if (state case final CheckoutReady ready when !ready.isPlacing) {
      emit(ready.copyWith(selectedAddressId: addressId));
    }
  }

  void selectMethod(String methodId) {
    if (state case final CheckoutReady ready when !ready.isPlacing) {
      emit(ready.copyWith(selectedMethodId: methodId));
    }
  }

  /// Sets (or with null clears) the shop to buy the order from.
  void setPickup(PickupPoint? pickup) {
    if (state case final CheckoutReady ready when !ready.isPlacing) {
      emit(ready.copyWith(pickup: pickup, clearPickup: pickup == null));
    }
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
      ),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(current.copyWith(placeFailure: failure)),
      (orderId) => emit(current.copyWith(placedOrderId: orderId)),
    );
  }
}
