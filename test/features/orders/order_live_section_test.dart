import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/domain/entities/order_item.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';
import 'package:hetta/features/orders/domain/entities/rider.dart';
import 'package:hetta/features/orders/domain/repositories/order_tracking_repository.dart';
import 'package:hetta/features/orders/domain/usecases/get_order_tracking_usecase.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/order_live_section.dart';

import '../../helpers/pump_localized.dart';

final class _FakeTrackingRepository implements OrderTrackingRepository {
  _FakeTrackingRepository(this.result);

  final Either<Failure, OrderTracking> result;

  @override
  Future<Either<Failure, OrderTracking>> getOrderTracking({
    required String orderId,
    required String languageCode,
  }) async => result;

  @override
  Future<Either<Failure, Unit>> respondToFee(
    String orderId, {
    required bool accept,
  }) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> respondToPrice(
    String changeId, {
    required bool accept,
  }) async => const Right(unit);
}

/// The live part of the order page, on its own.
Widget _screen(Either<Failure, OrderTracking> result) => Scaffold(
  body: BlocProvider<OrderTrackingCubit>(
    create: (_) => OrderTrackingCubit(
      GetOrderTrackingUseCase(_FakeTrackingRepository(result)),
    )..load(orderId: '12345', languageCode: 'en'),
    child: const SingleChildScrollView(child: OrderLiveSection()),
  ),
);

OrderTracking _tracking({OrderStatus status = OrderStatus.onTheWay}) =>
    OrderTracking(
      orderId: '12345',
      status: status,
      etaMinutes: 15,
      riderStep: RiderStep.pickedUp,
      rider: const Rider(
        name: 'Ahmed Mohamed',
        rating: 4.9,
        phone: '+20100',
        imageUrl: '',
      ),
      items: const [
        OrderItem(id: 'a', name: 'Burger', imageUrl: ''),
        OrderItem(id: 'b', name: 'Fries', imageUrl: ''),
        OrderItem(id: 'c', name: 'Cola', imageUrl: ''),
        OrderItem(id: 'd', name: 'Pizza', imageUrl: ''),
      ],
    );

void main() {
  testWidgets('an order on its way shows the steps, ETA and rider', (
    tester,
  ) async {
    await pumpLocalized(tester, _screen(Right(_tracking())));

    expect(find.text('Order progress'), findsOneWidget);
    expect(find.text('Order received'), findsOneWidget);
    expect(find.text('A rider took your order'), findsOneWidget);
    expect(find.text('On the way to you'), findsOneWidget);
    expect(find.text('Rider at your door'), findsOneWidget);

    final Finder list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('15 min'), 200, scrollable: list);
    expect(find.text('Estimated Delivery Time'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Ahmed Mohamed'),
      200,
      scrollable: list,
    );
    expect(find.text('4.9'), findsOneWidget);
  });

  testWidgets('a delivered order has no live part', (tester) async {
    await pumpLocalized(
      tester,
      _screen(Right(_tracking(status: OrderStatus.delivered))),
    );

    expect(find.text('Order progress'), findsNothing);
    expect(find.text('15 min'), findsNothing);
  });

  testWidgets('a failed read leaves the rest of the page alone', (
    tester,
  ) async {
    await pumpLocalized(tester, _screen(const Left(ServerFailure('down'))));

    expect(find.text('Order progress'), findsNothing);
    expect(find.text('Try again'), findsNothing);
  });
}
