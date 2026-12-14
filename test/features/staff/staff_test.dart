import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/admin/domain/repositories/admin_repository.dart';
import 'package:hetta/features/admin/domain/usecases/admin_catalog_usecases.dart';
import 'package:hetta/features/admin/domain/usecases/admin_team_usecases.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/domain/entities/rider_board.dart';
import 'package:hetta/features/rider/domain/entities/rider_rating.dart';
import 'package:hetta/features/rider/domain/entities/rider_stats.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/features/rider/domain/repositories/rider_repository.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/shared/data/models/staff_order_model.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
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

StaffOrder _order(
  String id,
  OrderStatus status, {
  bool mine = false,
  RiderStep step = RiderStep.accepted,
  ExtraFeeStatus fee = ExtraFeeStatus.none,
  double? pickupLat,
  double? pickupLng,
}) => StaffOrder(
  id: id,
  status: status,
  riderStep: step,
  createdAt: DateTime(2026),
  totalInPiasters: 10000,
  paymentMethod: 'cash',
  addressText: 'Street',
  customerName: 'Mona',
  customerPhone: '+201000000000',
  itemCount: 2,
  hasRider: mine,
  assignedToMe: mine,
  extraFeeStatus: fee,
  pickupLatitude: pickupLat,
  pickupLongitude: pickupLng,
);

final Uint8List _photo = Uint8List.fromList([1, 2, 3]);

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

  final List<RiderStep> marked = [];
  final List<Uint8List> photos = [];

  @override
  Future<Either<Failure, Unit>> markStep(
    String orderId,
    RiderStep step, {
    Uint8List? photo,
  }) async {
    marked.add(step);
    if (photo != null) photos.add(photo);
    final OrderStatus status = switch (step) {
      RiderStep.pickedUp || RiderStep.arrived => OrderStatus.onTheWay,
      RiderStep.delivered => OrderStatus.delivered,
      _ => OrderStatus.preparing,
    };
    orders[orderId] = _order(orderId, status, mine: true, step: step);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, RiderStats>> getStats() async =>
      const Right(RiderStats(averageRating: 4.5, ratings: 2));

  bool online = true;
  final List<(String, int)> offered = [];
  final List<String> withdrawn = [];
  final List<(String, int)> rated = [];

  @override
  Future<Either<Failure, bool>> isOnline() async => Right(online);

  @override
  Future<Either<Failure, bool>> setOnline(bool value) async {
    online = value;
    return Right(online);
  }

  @override
  Future<Either<Failure, Unit>> offerPrice(
    String orderId,
    int extraInPiasters,
  ) async {
    offered.add((orderId, extraInPiasters));
    orders[orderId] = _order(
      orderId,
      OrderStatus.pending,
      mine: true,
      fee: ExtraFeeStatus.proposed,
    );
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> withdrawPrice(String orderId) async {
    withdrawn.add(orderId);
    orders[orderId] = _order(orderId, OrderStatus.pending);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> rateCustomer(String orderId, int stars) async {
    rated.add((orderId, stars));
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> setPurchase(
    String orderId,
    int amountInPiasters,
    Uint8List receipt,
  ) async => const Right(unit);

  @override
  Future<Either<Failure, List<RiderRating>>> getRatings() async =>
      const Right([]);

  RiderWallet wallet = const RiderWallet(
    todayCollectedInPiasters: 10000,
    todayEarningsInPiasters: 2000,
    balanceInPiasters: 5000,
  );
  final List<int> withdrawals = [];

  @override
  Future<Either<Failure, RiderWallet>> getWallet() async => Right(wallet);

  @override
  Future<Either<Failure, Unit>> requestWithdrawal(int amountInPiasters) async {
    withdrawals.add(amountInPiasters);
    wallet = RiderWallet(
      balanceInPiasters: wallet.balanceInPiasters,
      pendingWithdrawalInPiasters: amountInPiasters,
    );
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> cancelWithdrawal() async {
    wallet = RiderWallet(balanceInPiasters: wallet.balanceInPiasters);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<LedgerEntry>>> getLedger() async =>
      const Right([]);

  @override
  Future<Either<Failure, RiderWalletStats>> getWalletStats(
    StatsPeriod period,
  ) async => Right(RiderWalletStats(period: period));

  @override
  Future<Either<Failure, Unit>> shareLocation(GeoPoint point) async =>
      const Right(unit);
}

RiderOrdersCubit _riderCubit(_Rider repo) => RiderOrdersCubit(
  GetRiderOrdersUseCase(repo),
  ClaimOrderUseCase(repo),
  MarkRiderStepUseCase(repo),
  RejectOrderUseCase(repo),
  null,
  null,
  OfferPriceUseCase(repo),
  WithdrawPriceUseCase(repo),
  RateCustomerUseCase(repo),
);

List<StaffOrder> _loaded(RiderOrdersCubit cubit) =>
    (cubit.state as Loaded<RiderBoard>).data.orders;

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
    test('take an order and mark every step in order', () async {
      final repo = _Rider();
      final cubit = _riderCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();

      expect(await cubit.claim('1'), isNull);
      expect(_loaded(cubit).single.assignedToMe, isTrue);
      expect(_loaded(cubit).single.riderStep, RiderStep.accepted);

      for (final RiderStep expected in [
        RiderStep.atStore,
        RiderStep.pickedUp,
        RiderStep.arrived,
        RiderStep.delivered,
      ]) {
        expect(
          await cubit.advance(_loaded(cubit).single, photo: _photo),
          isNull,
        );
        expect(_loaded(cubit).single.riderStep, expected);
      }
      expect(_loaded(cubit).single.status, OrderStatus.delivered);
      expect(repo.photos, isNotEmpty);
      expect(repo.marked, [
        RiderStep.atStore,
        RiderStep.pickedUp,
        RiderStep.arrived,
        RiderStep.delivered,
      ]);
    });

    test('a delivered order has no next step to mark', () async {
      final repo = _Rider();
      repo.orders['1'] = _order(
        '1',
        OrderStatus.delivered,
        mine: true,
        step: RiderStep.delivered,
      );
      final cubit = _riderCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();

      expect(
        await cubit.advance(_loaded(cubit).single),
        isA<ValidationFailure>(),
      );
      expect(repo.marked, isEmpty);
    });

    test('an order without a stored step takes it from its status', () {
      expect(RiderStep.resolve(null, OrderStatus.onTheWay), RiderStep.pickedUp);
      expect(
        RiderStep.resolve('arrived', OrderStatus.onTheWay),
        RiderStep.arrived,
      );
      expect(
        RiderStep.resolve(null, OrderStatus.preparing),
        RiderStep.accepted,
      );
    });

    test('an order another rider took reports a failure', () async {
      final repo = _Rider();
      repo.orders['1'] = _order('1', OrderStatus.preparing, mine: true);
      final cubit = _riderCubit(repo);
      addTearDown(cubit.close);

      expect(await cubit.claim('1'), isA<ServerFailure>());
    });
  });

  group('rider money', () {
    test('picking up without a photo is refused', () async {
      final _Rider rider = _Rider();
      final StaffOrder atStore = _order(
        '1',
        OrderStatus.preparing,
        mine: true,
        step: RiderStep.atStore,
      );
      final MarkRiderStepUseCase mark = MarkRiderStepUseCase(rider);

      expect((await mark(atStore)).isLeft(), isTrue);
      expect(rider.marked, isEmpty);
      expect((await mark(atStore, photo: _photo)).isRight(), isTrue);
      expect(rider.marked, [RiderStep.pickedUp]);
    });

    test('delivering without a photo of the handover is refused', () async {
      final _Rider rider = _Rider();
      final StaffOrder atDoor = _order(
        '1',
        OrderStatus.onTheWay,
        mine: true,
        step: RiderStep.arrived,
      );
      final MarkRiderStepUseCase mark = MarkRiderStepUseCase(rider);

      expect(
        (await mark(atDoor)).getLeft().toNullable(),
        const ValidationFailure('photo'),
      );
      expect(rider.marked, isEmpty);
      expect((await mark(atDoor, photo: _photo)).isRight(), isTrue);
      expect(rider.marked, [RiderStep.delivered]);
    });

    test(
      'a higher price is one of the allowed raises on an open order',
      () async {
        final _Rider rider = _Rider();
        final OfferPriceUseCase offer = OfferPriceUseCase(rider);
        final StaffOrder open = _order('1', OrderStatus.pending);
        final StaffOrder taken = _order('2', OrderStatus.pending, mine: true);

        expect(
          (await offer(open, 50)).getLeft().toNullable(),
          const ValidationFailure('raise'),
        );
        expect(
          (await offer(open, OfferPriceUseCase.maxRaise + 1)).isLeft(),
          isTrue,
        );
        expect((await offer(taken, 500)).isLeft(), isTrue);
        expect((await offer(open, 500)).isRight(), isTrue);
        expect(rider.offered, [('1', 500)]);
      },
    );

    test('the rider waits on their price, then can take it back', () async {
      final _Rider rider = _Rider();
      final cubit = _riderCubit(rider);
      addTearDown(cubit.close);
      await cubit.load();

      expect(await cubit.offerPrice(_loaded(cubit).single, 1000), isNull);
      final StaffOrder waiting = _loaded(cubit).single;
      expect(waiting.isMyPendingOffer, isTrue);
      expect(waiting.isMine, isFalse);
      final RiderBoard board = (cubit.state as Loaded<RiderBoard>).data;
      expect(board.available, [waiting]);
      expect(board.active, isEmpty);

      expect(await cubit.withdrawPrice(waiting), isNull);
      expect(rider.withdrawn, ['1']);
      expect(_loaded(cubit).single.hasRider, isFalse);
      expect(
        await cubit.withdrawPrice(_loaded(cubit).single),
        isA<ValidationFailure>(),
      );
    });

    test('only a delivered order of the rider gets 1 to 5 stars', () async {
      final _Rider rider = _Rider();
      final RateCustomerUseCase rate = RateCustomerUseCase(rider);
      final StaffOrder delivered = _order(
        '1',
        OrderStatus.delivered,
        mine: true,
        step: RiderStep.delivered,
      );
      final StaffOrder onTheWay = _order('2', OrderStatus.onTheWay, mine: true);

      expect((await rate(delivered, 0)).isLeft(), isTrue);
      expect((await rate(delivered, 6)).isLeft(), isTrue);
      expect((await rate(onTheWay, 5)).isLeft(), isTrue);
      expect((await rate(delivered, 4)).isRight(), isTrue);
      expect(rider.rated, [('1', 4)]);
    });

    test('the board sorts orders into open, active and history', () {
      final StaffOrder open = _order(
        '1',
        OrderStatus.pending,
        pickupLat: 31.2,
        pickupLng: 29.9,
      );
      final StaffOrder active = _order('2', OrderStatus.onTheWay, mine: true);
      final StaffOrder done = _order('3', OrderStatus.delivered, mine: true);
      final StaffOrder cancelled = _order(
        '4',
        OrderStatus.cancelled,
        mine: true,
      );
      final RiderBoard board = RiderBoard(
        orders: [open, active, done, cancelled],
      );

      expect(board.available, [open]);
      expect(board.active, [active]);
      expect(board.history, [done, cancelled]);
      expect(board.byId('3'), done);
      expect(board.byId('9'), isNull);
      expect(board.kmToPickup(open), isNull);

      final RiderBoard located = RiderBoard(
        orders: board.orders,
        here: const GeoPoint(31.21, 29.9),
      );
      final double km = located.kmToPickup(open)!;
      // About 1.1 km in a straight line, a third more by road.
      expect(km, closeTo(1.11 * RiderBoard.roadFactor, 0.05));
      expect(located.kmToPickup(active), isNull);
    });

    test('an order waiting for a price answer is waiting for the customer', () {
      final StaffOrder order = StaffOrderModel.fromJson({
        'id': 3,
        'status': 'preparing',
        'rider_id': 'me',
        'rider_step': 'accepted',
        'price_pending': true,
      }, myId: 'me');
      expect(order.pricePending, isTrue);
      expect(order.awaitingFeeAnswer, isTrue);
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
      'rider_step': 'at_store',
    }, myId: 'me');

    expect(order.id, '12345');
    expect(order.status, OrderStatus.onTheWay);
    expect(order.totalInPiasters, 18500);
    expect(order.hasLocation, isTrue);
    expect(order.assignedToMe, isTrue);
    expect(order.itemCount, 3);
    expect(order.riderStep, RiderStep.atStore);
  });
}
