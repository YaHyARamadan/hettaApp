import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/domain/entities/order_item.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';
import 'package:hetta/features/orders/domain/entities/rider.dart';
import 'package:hetta/features/orders/domain/repositories/order_tracking_repository.dart';
import 'package:hetta/features/orders/domain/usecases/get_order_tracking_usecase.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:hetta/features/orders/presentation/order_tracking/order_tracking_screen.dart';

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
}

OrderTrackingScreen _screen(Either<Failure, OrderTracking> result) =>
    OrderTrackingScreen(
      orderId: '12345',
      cubit: OrderTrackingCubit(
        GetOrderTrackingUseCase(_FakeTrackingRepository(result)),
      ),
    );

OrderTracking _tracking({OrderStatus status = OrderStatus.onTheWay}) =>
    OrderTracking(
      orderId: '12345',
      status: status,
      etaMinutes: 15,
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
  testWidgets('shows the timeline, ETA, rider and order details', (
    tester,
  ) async {
    await pumpLocalized(tester, _screen(Right(_tracking())));

    expect(find.text('Order Tracking'), findsOneWidget);
    expect(find.text('Preparing'), findsOneWidget);
    expect(find.text('On the Way'), findsOneWidget);
    expect(find.text('Estimated Delivery Time'), findsOneWidget);
    expect(find.text('15 min'), findsOneWidget);
    expect(find.text('Ahmed Mohamed'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);

    await tester.drag(find.text('Ahmed Mohamed'), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.text('#12345'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
  });

  testWidgets('a delivered order replaces the ETA with a message', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      _screen(Right(_tracking(status: OrderStatus.delivered))),
    );

    expect(find.text('Your order has arrived. Enjoy!'), findsOneWidget);
    expect(find.text('15 min'), findsNothing);
  });

  testWidgets('error state shows retry', (tester) async {
    await pumpLocalized(tester, _screen(const Left(ServerFailure('down'))));

    expect(find.text('Try again'), findsOneWidget);
  });
}
