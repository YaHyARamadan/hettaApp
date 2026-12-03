import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/admin/domain/repositories/admin_repository.dart';
import 'package:hetta/features/admin/domain/usecases/admin_catalog_usecases.dart';
import 'package:hetta/features/admin/domain/usecases/admin_team_usecases.dart';
import 'package:hetta/features/rider/domain/repositories/rider_repository.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/shared/data/models/staff_order_model.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';

final class _Admin implements AdminRepository {
  final List<String> calls = [];

  @override
  Future<Either<Failure, Unit>> saveProduct(ManagedProduct product) async {
    calls.add('save:${product.nameEn}');
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> setRole(String email, UserRole role) async {
    calls.add('role:$email:${role.name}');
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> createStaff(NewStaffAccount account) async {
    calls.add('create:${account.email}:${account.role.name}');
    return const Right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

StaffOrder _order(String id, OrderStatus status, {bool mine = false}) =>
    StaffOrder(
      id: id,
      status: status,
      createdAt: DateTime(2026),
      totalInPiasters: 10000,
      paymentMethod: 'cash',
      addressText: 'Street',
      customerName: 'Mona',
      customerPhone: '+201000000000',
      itemCount: 2,
      hasRider: mine,
      assignedToMe: mine,
    );

final class _Rider implements RiderRepository {
  final Map<String, StaffOrder> orders = {
    '1': _order('1', OrderStatus.preparing),
  };

  @override
  Future<Either<Failure, List<StaffOrder>>> getOrders() async =>
      Right(orders.values.toList());

  @override
  Future<Either<Failure, Unit>> reject(String orderId) async {
    orders.remove(orderId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> claim(
    String orderId, {
    int extraFeeInPiasters = 0,
  }) async {
    final StaffOrder? order = orders[orderId];
    if (order == null || order.hasRider) {
      return const Left(ServerFailure('order is no longer available'));
    }
    orders[orderId] = _order(orderId, order.status, mine: true);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> pickUp(String orderId) async {
    orders[orderId] = _order(orderId, OrderStatus.onTheWay, mine: true);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> shareLocation(GeoPoint point) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> deliver(String orderId) async {
    orders[orderId] = _order(orderId, OrderStatus.delivered, mine: true);
    return const Right(unit);
  }
}

RiderOrdersCubit _riderCubit(_Rider repo) => RiderOrdersCubit(
  GetRiderOrdersUseCase(repo),
  ClaimOrderUseCase(repo),
  PickUpOrderUseCase(repo),
  DeliverOrderUseCase(repo),
  RejectOrderUseCase(repo),
);

List<StaffOrder> _loaded(RiderOrdersCubit cubit) =>
    (cubit.state as Loaded<List<StaffOrder>>).data;

void main() {
  group('admin rules', () {
    test('a product without a name, category or price is not sent', () async {
      final repo = _Admin();
      final result = await SaveProductUseCase(repo)(
        const ManagedProduct(
          nameEn: 'Tea',
          nameAr: 'شاي',
          categoryId: 'drinks',
        ),
      );

      expect(result.getLeft().toNullable(), isA<ValidationFailure>());
      expect(repo.calls, isEmpty);
    });

    test('a complete product is saved', () async {
      final repo = _Admin();
      await SaveProductUseCase(repo)(
        const ManagedProduct(
          nameEn: 'Tea',
          nameAr: 'شاي',
          categoryId: 'drinks',
          priceInPiasters: 1500,
        ),
      );

      expect(repo.calls, ['save:Tea']);
    });

    test('roles are given by a cleaned-up email only', () async {
      final repo = _Admin();
      final bad = await SetRoleUseCase(repo)('nobody', UserRole.rider);
      await SetRoleUseCase(repo)('  Rider@Hetta.com ', UserRole.rider);

      expect(bad.getLeft().toNullable(), isA<ValidationFailure>());
      expect(repo.calls, ['role:rider@hetta.com:rider']);
    });
  });

  test(
    'a staff account needs a name, a real email and a 6+ password',
    () async {
      final repo = _Admin();
      final create = CreateStaffUseCase(repo);
      final bad = await create(
        const NewStaffAccount(
          name: 'Ali',
          email: 'ali',
          phone: '',
          password: '123',
        ),
      );
      await create(
        const NewStaffAccount(
          name: 'Ali',
          email: 'ali@hetta.app',
          phone: '0100',
          password: 'secret1',
        ),
      );

      expect(bad.getLeft().toNullable(), isA<ValidationFailure>());
      expect(repo.calls, ['create:ali@hetta.app:rider']);
    },
  );

  group('rider flow', () {
    test('take, pick up and deliver an order', () async {
      final repo = _Rider();
      final cubit = _riderCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();

      expect(await cubit.claim('1'), isNull);
      expect(_loaded(cubit).single.assignedToMe, isTrue);
      await cubit.pickUp('1');
      expect(_loaded(cubit).single.status, OrderStatus.onTheWay);
      await cubit.deliver('1');
      expect(_loaded(cubit).single.status, OrderStatus.delivered);
    });

    test('an order another rider took reports a failure', () async {
      final repo = _Rider();
      repo.orders['1'] = _order('1', OrderStatus.preparing, mine: true);
      final cubit = _riderCubit(repo);
      addTearDown(cubit.close);

      expect(await cubit.claim('1'), isA<ServerFailure>());
    });
  });

  test('a staff_orders row maps to a staff order', () {
    final StaffOrder order = StaffOrderModel.fromJson({
      'id': 12345,
      'status': 'onTheWay',
      'created_at': '2026-12-03T10:00:00Z',
      'total_piasters': 18500,
      'payment_method': 'cash',
      'address_text': '1 Sea St',
      'lat': 31.2,
      'lng': 29.9,
      'customer_name': 'Mona',
      'customer_phone': '+201000000000',
      'item_count': 3,
      'rider_id': 'me',
      'rider_name': 'Ali',
    }, myId: 'me');

    expect(order.id, '12345');
    expect(order.status, OrderStatus.onTheWay);
    expect(order.totalInPiasters, 18500);
    expect(order.hasLocation, isTrue);
    expect(order.assignedToMe, isTrue);
    expect(order.itemCount, 3);
  });
}
