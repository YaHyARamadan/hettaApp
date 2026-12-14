import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/rider/domain/repositories/rider_repository.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/shared/data/models/staff_order_model.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

final class _Repo implements RiderRepository {
  final List<String> calls = [];

  @override
  Future<Either<Failure, Unit>> setPurchase(
    String orderId,
    int amountInPiasters,
    Uint8List receipt,
  ) async {
    calls.add('purchase:$orderId:$amountInPiasters');
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> markStep(
    String orderId,
    RiderStep step, {
    Uint8List? photo,
  }) async {
    calls.add('step:$orderId:${step.name}');
    return const Right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

StaffOrder _private({
  RiderStep step = RiderStep.atStore,
  int? purchase,
  bool mine = true,
}) => StaffOrder(
  id: '7',
  status: OrderStatus.preparing,
  riderStep: step,
  createdAt: DateTime(2026),
  totalInPiasters: 2500,
  deliveryFeeInPiasters: 2500,
  paymentMethod: 'cash',
  addressText: 'Street',
  customerName: 'Mona',
  customerPhone: '+201000000000',
  itemCount: 1,
  hasRider: mine,
  assignedToMe: mine,
  isPrivate: true,
  purchaseInPiasters: purchase,
);

final Uint8List _receipt = Uint8List.fromList([1, 2, 3]);

String? _reason(Either<Failure, Unit> result) =>
    result.getLeft().toNullable()?.message;

void main() {
  late _Repo repo;
  setUp(() => repo = _Repo());

  group('needsPurchase', () {
    test('a private order at the shop needs its bill', () {
      expect(_private().needsPurchase, isTrue);
      expect(_private(step: RiderStep.accepted).needsPurchase, isTrue);
    });

    test('not once the bill is in, after pickup, or for someone else', () {
      expect(_private(purchase: 12000).needsPurchase, isFalse);
      expect(_private(step: RiderStep.pickedUp).needsPurchase, isFalse);
      expect(_private(mine: false).needsPurchase, isFalse);
    });
  });

  group('SetPurchaseUseCase', () {
    test('sends the amount and the receipt', () async {
      final result = await SetPurchaseUseCase(repo)(
        _private(),
        12000,
        _receipt,
      );
      expect(result.isRight(), isTrue);
      expect(repo.calls, ['purchase:7:12000']);
    });

    test('refuses an amount out of range', () async {
      final SetPurchaseUseCase set = SetPurchaseUseCase(repo);
      expect(_reason(await set(_private(), 50, _receipt)), 'purchase amount');
      expect(
        _reason(await set(_private(), 10000001, _receipt)),
        'purchase amount',
      );
      expect(repo.calls, isEmpty);
    });

    test('needs the receipt photo', () async {
      final result = await SetPurchaseUseCase(repo)(_private(), 12000, null);
      expect(_reason(result), 'photo');
      expect(repo.calls, isEmpty);
    });

    test('refuses an order whose bill is already in', () async {
      final result = await SetPurchaseUseCase(repo)(
        _private(purchase: 9000),
        12000,
        _receipt,
      );
      expect(result.isLeft(), isTrue);
      expect(repo.calls, isEmpty);
    });
  });

  test('a private order cannot be picked up before its bill', () async {
    final result = await MarkRiderStepUseCase(repo)(
      _private(),
      photo: _receipt,
    );
    expect(_reason(result), 'purchase');
    expect(repo.calls, isEmpty);

    final after = await MarkRiderStepUseCase(repo)(
      _private(purchase: 12000),
      photo: _receipt,
    );
    expect(after.isRight(), isTrue);
    expect(repo.calls, ['step:7:pickedUp']);
  });

  test('a staff_orders row carries the private order and its bill', () {
    final StaffOrder order = StaffOrderModel.fromJson({
      'id': 7,
      'status': 'preparing',
      'rider_id': 'me',
      'rider_step': 'at_store',
      'is_custom': true,
      'purchase_piasters': 12000,
      'receipt_url': 'https://x/pickup-photos/7/1.jpg',
    }, myId: 'me');
    expect(order.isPrivate, isTrue);
    expect(order.purchaseInPiasters, 12000);
    expect(order.receiptUrl, 'https://x/pickup-photos/7/1.jpg');
    expect(order.needsPurchase, isFalse);
  });
}
