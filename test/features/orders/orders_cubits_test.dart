import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/features/catalog/domain/entities/category_shelf.dart';
import 'package:hetta/features/catalog/domain/entities/product_details.dart';
import 'package:hetta/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/features/orders/domain/entities/order_summary.dart';
import 'package:hetta/features/orders/domain/repositories/orders_repository.dart';
import 'package:hetta/features/orders/domain/usecases/orders_usecases.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_cubit.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_state.dart';
import 'package:hetta/features/orders/presentation/orders/cubit/orders_cubit.dart';
import 'package:hetta/features/orders/presentation/orders/cubit/orders_state.dart';

OrderSummary _summary(String id, OrderStatus status) => OrderSummary(
  id: id,
  status: status,
  createdAt: DateTime(2026, 11, 2),
  totalInPiasters: 10000,
  itemCount: 1,
);

final OrderDetails _delivered = OrderDetails(
  id: '1',
  status: OrderStatus.delivered,
  createdAt: DateTime(2026, 11, 2),
  lines: const [
    OrderLine(
      productId: 'burger',
      name: 'Burger',
      imageUrl: '',
      quantity: 2,
      unitPriceInPiasters: 12000,
    ),
  ],
  subtotalInPiasters: 24000,
  deliveryFeeInPiasters: 2000,
  discountInPiasters: 0,
  totalInPiasters: 26000,
);

final class _FakeOrders implements OrdersRepository {
  _FakeOrders({
    this.orders = const Right([]),
    Either<Failure, OrderDetails>? details,
  }) : details = details ?? Right(_delivered);

  final Either<Failure, List<OrderSummary>> orders;
  final Either<Failure, OrderDetails> details;
  final List<(String, int)> rated = [];

  @override
  Future<Either<Failure, List<OrderSummary>>> getOrders() async => orders;

  @override
  Future<Either<Failure, OrderDetails>> getOrderDetails(String id) async =>
      details;

  @override
  Future<Either<Failure, int>> clearHistory() async => const Right(0);

  @override
  Future<Either<Failure, Unit>> cancelOrder(String id) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> rateOrder(String id, int stars) async {
    rated.add((id, stars));
    return const Right(unit);
  }
}

final class _FakeCatalog implements CatalogRepository {
  _FakeCatalog({this.fail = false});

  final bool fail;

  @override
  Future<Either<Failure, ProductDetails>> getProductDetails({
    required String productId,
    required String languageCode,
  }) async => fail
      ? const Left(NetworkFailure('offline'))
      : Right(
          ProductDetails(
            product: Product(
              id: productId,
              name: 'Burger',
              priceInPiasters: 13000,
              imageUrl: '',
            ),
          ),
        );

  @override
  Future<Either<Failure, List<Category>>> getCategories({
    required String languageCode,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    required String categoryId,
    required String languageCode,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, List<CategoryShelf>>> getShelves({
    required String languageCode,
  }) => throw UnimplementedError();
}

OrderDetailsCubit _detailsCubit(_FakeOrders orders, {_FakeCatalog? catalog}) =>
    OrderDetailsCubit(
      GetOrderDetailsUseCase(orders),
      RateOrderUseCase(orders),
      CancelOrderUseCase(orders),
      ReorderUseCase(catalog ?? _FakeCatalog()),
    );

void main() {
  group('OrdersCubit', () {
    late OrdersCubit cubit;

    setUp(() async {
      cubit = OrdersCubit(
        GetOrdersUseCase(
          _FakeOrders(
            orders: Right([
              _summary('1', OrderStatus.delivered),
              _summary('2', OrderStatus.onTheWay),
              _summary('3', OrderStatus.preparing),
              _summary('4', OrderStatus.pending),
              _summary('5', OrderStatus.cancelled),
            ]),
          ),
        ),
        ClearOrderHistoryUseCase(_FakeOrders()),
      );
      await cubit.load();
    });

    tearDown(() => cubit.close());

    List<String> ids() => [for (final o in cubit.state.filtered) o.id];

    test('all shows every order, cancelled included', () {
      expect(ids(), ['1', '2', '3', '4', '5']);
    });

    test('pending also covers orders being prepared', () {
      cubit.selectFilter(OrdersFilter.pending);

      expect(ids(), ['3', '4']);
    });

    test('on the way and delivered each show their own', () {
      cubit.selectFilter(OrdersFilter.onTheWay);
      expect(ids(), ['2']);

      cubit.selectFilter(OrdersFilter.delivered);
      expect(ids(), ['1']);
    });

    test('a failed load reports the error', () async {
      final failing = OrdersCubit(
        GetOrdersUseCase(
          _FakeOrders(orders: const Left(NetworkFailure('offline'))),
        ),
        ClearOrderHistoryUseCase(_FakeOrders()),
      );
      addTearDown(failing.close);

      await failing.load();

      expect(failing.state.status, OrdersLoadStatus.error);
    });
  });

  group('OrderDetailsCubit', () {
    test('load shows the order', () async {
      final cubit = _detailsCubit(_FakeOrders());
      addTearDown(cubit.close);

      await cubit.load('1');

      expect((cubit.state as OrderDetailsLoaded).details.id, '1');
    });

    test('rating a delivered order saves it and shows the stars', () async {
      final orders = _FakeOrders();
      final cubit = _detailsCubit(orders);
      addTearDown(cubit.close);
      await cubit.load('1');

      await cubit.rate(4);

      expect(orders.rated, [('1', 4)]);
      expect((cubit.state as OrderDetailsLoaded).details.rating, 4);
    });

    test('cancelling an order shows it as cancelled', () async {
      final cubit = _detailsCubit(_FakeOrders());
      addTearDown(cubit.close);
      await cubit.load('1');

      await cubit.cancel();

      expect(
        (cubit.state as OrderDetailsLoaded).details.status,
        OrderStatus.cancelled,
      );
    });

    test('reorder returns the products at today\'s price', () async {
      final cubit = _detailsCubit(_FakeOrders());
      addTearDown(cubit.close);
      await cubit.load('1');

      await cubit.reorder('en');

      final lines = (cubit.state as OrderDetailsLoaded).reorderLines!;
      expect(lines.single.product.priceInPiasters, 13000);
      expect(lines.single.quantity, 2);
    });

    test('a failed reorder keeps the order and reports it', () async {
      final cubit = _detailsCubit(
        _FakeOrders(),
        catalog: _FakeCatalog(fail: true),
      );
      addTearDown(cubit.close);
      await cubit.load('1');

      await cubit.reorder('en');

      final state = cubit.state as OrderDetailsLoaded;
      expect(state.reorderLines, isNull);
      expect(state.actionFailure, const NetworkFailure('offline'));
      expect(state.isBusy, false);
    });
  });
}
