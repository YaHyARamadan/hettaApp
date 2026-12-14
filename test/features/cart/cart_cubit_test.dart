import 'package:hetta/features/cart/domain/entities/promo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/cart/data/models/cart_item_model.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/cart/domain/entities/pricing.dart';
import 'package:hetta/features/cart/domain/repositories/cart_repository.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_state.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/shared/domain/entities/product_option.dart';

final class _FakeCartRepository implements CartRepository {
  List<CartItem> stored = [];
  Pricing pricing = const Pricing(
    deliveryFeeInPiasters: 2000,
    freeDeliveryFromInPiasters: 30000,
    etaMinutes: 30,
    isMember: false,
  );

  @override
  Future<List<CartItem>> loadCart() async => stored;

  @override
  Future<void> saveCart(List<CartItem> items) async => stored = items;

  @override
  Future<Either<Failure, Promo>> validatePromo(String code) async =>
      code.toUpperCase() == 'HETTA10'
      ? const Right(Promo(percent: 10))
      : const Left(ServerFailure('invalid'));

  @override
  Future<Either<Failure, Pricing>> loadPricing() async => Right(pricing);
}

const Product _burger = Product(
  id: 'burger',
  name: 'Burger',
  priceInPiasters: 12000,
  imageUrl: '',
);
const Product _cola = Product(
  id: 'cola',
  name: 'Cola',
  priceInPiasters: 2000,
  imageUrl: '',
);
const ProductOption _large = ProductOption(
  id: 'large',
  name: 'Large',
  priceDeltaInPiasters: 2000,
);
const ProductOption _cheese = ProductOption(
  id: 'cheese',
  name: 'Cheese',
  priceDeltaInPiasters: 1500,
);

void main() {
  late _FakeCartRepository repository;
  late CartCubit cubit;

  setUp(() {
    repository = _FakeCartRepository();
    cubit = CartCubit(repository);
  });

  tearDown(() => cubit.close());

  test('adding the same configuration twice merges the lines', () async {
    await cubit.add(_burger);
    await cubit.add(_burger, quantity: 2);

    expect(cubit.state.items, hasLength(1));
    expect(cubit.state.items.single.quantity, 3);
    expect(cubit.state.itemCount, 3);
  });

  test('a different size or add-on is its own line', () async {
    await cubit.add(_burger);
    await cubit.add(_burger, size: _large);
    await cubit.add(_burger, size: _large, addOns: [_cheese]);

    expect(cubit.state.items, hasLength(3));
  });

  test('the unit price includes the size and add-ons', () async {
    await cubit.add(_burger, size: _large, addOns: [_cheese], quantity: 2);

    final CartItem item = cubit.state.items.single;
    expect(item.unitPriceInPiasters, 12000 + 2000 + 1500);
    expect(item.totalInPiasters, (12000 + 2000 + 1500) * 2);
  });

  test('decrementing the last unit removes the line', () async {
    await cubit.add(_cola);

    await cubit.decrement(cubit.state.items.single.key);

    expect(cubit.state.items, isEmpty);
  });

  test('delivery costs EGP 20 below EGP 300 and is free from it', () async {
    await cubit.refreshPricing();
    await cubit.add(_cola);
    expect(cubit.state.summary.deliveryFeeInPiasters, 2000);
    expect(cubit.state.summary.totalInPiasters, 2000 + 2000);

    await cubit.add(_burger, quantity: 3);
    expect(cubit.state.summary.subtotalInPiasters, 2000 + 36000);
    expect(cubit.state.summary.deliveryFeeInPiasters, 0);
  });

  test('a valid promo code discounts the subtotal', () async {
    await cubit.refreshPricing();
    await cubit.add(_burger);

    await cubit.applyPromo('hetta10');

    expect(cubit.state.promoStatus, PromoStatus.applied);
    expect(cubit.state.summary.discountInPiasters, 1200);
    expect(cubit.state.summary.totalInPiasters, 12000 + 2000 - 1200);
  });

  test('an invalid promo code is flagged and gives no discount', () async {
    await cubit.add(_burger);

    await cubit.applyPromo('NOPE');

    expect(cubit.state.promoStatus, PromoStatus.invalid);
    expect(cubit.state.summary.discountInPiasters, 0);
  });

  test('changes are saved and restored on load', () async {
    await cubit.add(_burger, size: _large);

    final CartCubit restored = CartCubit(repository);
    addTearDown(restored.close);
    await restored.load();

    expect(restored.state.items.single.size, _large);
  });

  test('clear empties the cart and the promo', () async {
    await cubit.add(_burger);
    await cubit.applyPromo('HETTA10');

    await cubit.clear();

    expect(cubit.state.items, isEmpty);
    expect(cubit.state.promoStatus, PromoStatus.none);
    expect(repository.stored, isEmpty);
  });

  test('a HETTA Plus member never pays delivery', () async {
    repository.pricing = const Pricing(
      deliveryFeeInPiasters: 2000,
      freeDeliveryFromInPiasters: 30000,
      etaMinutes: 30,
      isMember: true,
    );
    await cubit.refreshPricing();
    await cubit.add(_cola);

    expect(cubit.state.summary.deliveryFeeInPiasters, 0);
  });

  test('before the rules arrive no delivery fee is invented', () async {
    await cubit.add(_cola);
    expect(cubit.state.pricing.isLoaded, isFalse);
    expect(cubit.state.summary.deliveryFeeInPiasters, 0);
  });

  test('a note makes its own line and is kept with the cart', () async {
    await cubit.add(_burger);
    await cubit.add(_burger, note: '  no onions ');
    await cubit.add(_burger, note: 'no onions');

    expect(cubit.state.items, hasLength(2));
    expect(cubit.state.items.last.note, 'no onions');
    expect(cubit.state.items.last.quantity, 2);
    expect(repository.stored.last.note, 'no onions');
  });

  test('a saved note survives the trip to the device and back', () {
    const CartItem item = CartItem(
      product: _burger,
      quantity: 1,
      note: 'extra sauce',
    );
    final CartItem back = CartItemModel.fromJson(CartItemModel.toJson(item));
    expect(back.note, 'extra sauce');
    expect(back.key, item.key);
  });
}
