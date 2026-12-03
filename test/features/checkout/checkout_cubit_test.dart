import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/new_address.dart';
import 'package:hetta/features/addresses/domain/repositories/address_repository.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/features/checkout/domain/entities/place_order_request.dart';
import 'package:hetta/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:hetta/features/checkout/domain/usecases/place_order_usecase.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_cubit.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_state.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/domain/repositories/payment_repository.dart';
import 'package:hetta/features/payment/domain/usecases/payment_usecases.dart';

const Address _home = Address(
  id: 'home',
  type: AddressType.home,
  label: 'Home',
  street: '123 Main St',
  city: 'Alexandria',
  isDefault: false,
);
const Address _work = Address(
  id: 'work',
  type: AddressType.work,
  label: 'Work',
  street: '45 Business Ave',
  city: 'Alexandria',
  isDefault: true,
);

final class _Addresses implements AddressRepository {
  _Addresses(this.result);

  final Either<Failure, List<Address>> result;

  @override
  Future<Either<Failure, List<Address>>> getAddresses({
    required String languageCode,
  }) async => result;

  @override
  Future<Either<Failure, Address>> addAddress(NewAddress address) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> setDefaultAddress(String addressId) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> deleteAddress(String addressId) async =>
      throw UnimplementedError();
}

final class _Payments implements PaymentRepository {
  String? preferred;

  @override
  Future<Either<Failure, List<PaymentMethod>>> getPaymentMethods() async =>
      const Right([
        PaymentMethod(id: 'cash', type: PaymentMethodType.cash),
        PaymentMethod(id: 'card', type: PaymentMethodType.card),
      ]);

  @override
  String? preferredMethodId() => preferred;

  @override
  Future<void> setPreferredMethod(String methodId) async =>
      preferred = methodId;
}

final class _Checkout implements CheckoutRepository {
  _Checkout([this.result = const Right('12345')]);

  final Either<Failure, String> result;
  PlaceOrderRequest? placed;

  @override
  Future<Either<Failure, String>> placeOrder(PlaceOrderRequest request) async {
    placed = request;
    return result;
  }
}

const List<CartItem> _items = [
  CartItem(
    product: Product(
      id: 'burger',
      name: 'Burger',
      priceInPiasters: 12000,
      imageUrl: '',
    ),
    quantity: 2,
  ),
];

CheckoutCubit _cubit({
  Either<Failure, List<Address>> addresses = const Right([_home, _work]),
  _Payments? payments,
  _Checkout? checkout,
}) {
  final paymentRepository = payments ?? _Payments();
  return CheckoutCubit(
    GetAddressesUseCase(_Addresses(addresses)),
    GetPaymentMethodsUseCase(paymentRepository),
    GetPreferredPaymentMethodUseCase(paymentRepository),
    PlaceOrderUseCase(checkout ?? _Checkout()),
  );
}

void main() {
  test('load picks the default address and the first method', () async {
    final cubit = _cubit();
    addTearDown(cubit.close);

    await cubit.load('en');

    final state = cubit.state as CheckoutReady;
    expect(state.selectedAddressId, 'work');
    expect(state.selectedMethodId, 'cash');
  });

  test('load prefers the payment method the user saved', () async {
    final payments = _Payments()..preferred = 'card';
    final cubit = _cubit(payments: payments);
    addTearDown(cubit.close);

    await cubit.load('en');

    expect((cubit.state as CheckoutReady).selectedMethodId, 'card');
  });

  test('a failed address load shows the error state', () async {
    final cubit = _cubit(addresses: const Left(NetworkFailure('offline')));
    addTearDown(cubit.close);

    await cubit.load('en');

    expect(cubit.state, isA<CheckoutLoadError>());
  });

  test('placeOrder sends the cart, address, method and promo', () async {
    final checkout = _Checkout();
    final cubit = _cubit(checkout: checkout);
    addTearDown(cubit.close);
    await cubit.load('en');
    cubit
      ..selectAddress('home')
      ..selectMethod('card');

    await cubit.placeOrder(_items, promoCode: 'HETTA10');

    expect(checkout.placed?.addressId, 'home');
    expect(checkout.placed?.paymentMethodId, 'card');
    expect(checkout.placed?.promoCode, 'HETTA10');
    expect(checkout.placed?.items, _items);
    expect((cubit.state as CheckoutReady).placedOrderId, '12345');
  });

  test('a failed order keeps the form and reports it', () async {
    final cubit = _cubit(
      checkout: _Checkout(const Left(ServerFailure('down'))),
    );
    addTearDown(cubit.close);
    await cubit.load('en');

    await cubit.placeOrder(_items);

    final state = cubit.state as CheckoutReady;
    expect(state.placeFailure, const ServerFailure('down'));
    expect(state.isPlacing, false);
    expect(state.placedOrderId, isNull);
  });

  test('placeOrder needs an address', () async {
    final checkout = _Checkout();
    final cubit = _cubit(addresses: const Right([]), checkout: checkout);
    addTearDown(cubit.close);
    await cubit.load('en');

    await cubit.placeOrder(_items);

    expect(checkout.placed, isNull);
  });
}
