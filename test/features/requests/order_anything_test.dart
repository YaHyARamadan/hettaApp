import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/requests/data/datasources/requests_remote_datasource.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/entities/request_draft.dart';
import 'package:hetta/features/requests/domain/repositories/requests_repository.dart';
import 'package:hetta/features/requests/domain/usecases/requests_usecases.dart';
import 'package:hetta/features/requests/presentation/my_requests/cubit/my_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/my_requests/widgets/transfer_reference_sheet.dart';
import 'package:hetta/features/requests/presentation/new_request/cubit/new_request_cubit.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/requests_fake.dart';
import '../../helpers/pump_localized.dart';
import '../../helpers/test_dependencies.dart';

final class _Repo implements RequestsRepository {
  RequestDraft? draft;
  String? reference;

  @override
  Future<Either<Failure, String>> create(RequestDraft draft) async {
    this.draft = draft;
    return const Right('12400');
  }

  @override
  Future<Either<Failure, String>> accept(
    String offerId, {
    String? paymentReference,
  }) async {
    reference = paymentReference;
    return const Right('1');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const PickupPoint _shop = PickupPoint(
  point: GeoPoint(31.2, 29.9),
  label: 'Shop',
);

CustomRequest _request(String method) => CustomRequest(
  id: 'r0',
  description: 'Oranges',
  pickupLabel: 'Shop',
  pickup: _shop.point,
  status: RequestStatus.open,
  createdAt: DateTime(2026, 12, 7),
  paymentMethodId: method,
);

void main() {
  group('CreateRequestUseCase', () {
    test('needs the kind, where from and to, and the payment', () async {
      final _Repo repo = _Repo();
      final CreateRequestUseCase create = CreateRequestUseCase(repo);
      for (final (RequestKind? kind, PickupPoint? from, String? to, String? pay)
          in [
            (null, _shop, 'home', 'cash'),
            (RequestKind.market, null, 'home', 'cash'),
            (RequestKind.market, _shop, null, 'cash'),
            (RequestKind.market, _shop, 'home', null),
          ]) {
        final result = await create(
          description: 'Oranges',
          kind: kind,
          pickup: from,
          addressId: to,
          paymentMethodId: pay,
        );
        expect(result.getLeft().toNullable(), isA<ValidationFailure>());
      }
      expect(repo.draft, isNull);
    });

    test('sends a trimmed draft', () async {
      final _Repo repo = _Repo();
      await CreateRequestUseCase(repo)(
        description: '  2 kg oranges ',
        kind: RequestKind.parcel,
        pickup: _shop,
        addressId: 'work',
        paymentMethodId: 'instapay',
        placeId: 'p1',
      );
      expect(
        repo.draft,
        const RequestDraft(
          description: '2 kg oranges',
          kind: RequestKind.parcel,
          pickup: _shop,
          addressId: 'work',
          paymentMethodId: 'instapay',
          placeId: 'p1',
        ),
      );
    });
  });

  test('a transfer needs its reference before accepting', () async {
    final _Repo repo = _Repo();
    final AcceptOfferUseCase accept = AcceptOfferUseCase(repo);
    final missing = await accept('o1', needsReference: true);
    expect(missing.getLeft().toNullable(), isA<ValidationFailure>());
    await accept('o1', needsReference: true, paymentReference: ' 12345 ');
    expect(repo.reference, '12345');
    await accept('o1');
    expect(repo.reference, isNull);
  });

  test('kinds read from the database fall back to "other"', () {
    expect(RequestKind.parse('parcel'), RequestKind.parcel);
    expect(RequestKind.parse(null), RequestKind.other);
    expect(RequestKind.choices, isNot(contains(RequestKind.other)));
    expect(_request('vodafone_cash').paysByTransfer, isTrue);
    expect(_request('card').paysByTransfer, isFalse);
  });

  group('with the app', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      await configureTestDependencies(signedIn: true);
    });
    tearDown(getIt.reset);

    test('started from a place, it is a restaurant order', () async {
      final NewRequestCubit cubit = getIt<NewRequestCubit>();
      await cubit.start('en', pickup: _shop, placeId: 'p1');
      expect(cubit.state.kind, RequestKind.restaurant);
      expect(cubit.state.showIntro, isTrue);
      expect(cubit.state.methodId, 'cash');
      // Grandma's house has no map point: it can't be a pickup.
      expect(cubit.state.pickupAddresses.map((a) => a.id), ['home', 'work']);
      cubit.setPickupAddress(cubit.state.pickupAddresses.last);
      expect(cubit.state.placeId, isNull);
      expect(cubit.state.pickupAddressId, 'work');
      await cubit.close();
    });

    test('accepting a transfer-paid request sends the reference', () async {
      final MyRequestsCubit cubit = getIt<MyRequestsCubit>();
      final RequestsMockDataSource source =
          getIt<RequestsRemoteDataSource>() as RequestsMockDataSource;
      final missing = await cubit.accept(_request('instapay'), 'o1');
      expect(missing.isLeft(), isTrue);
      expect(source.accepted, isEmpty);
      final done = await cubit.accept(
        _request('instapay'),
        'o1',
        paymentReference: '12345',
      );
      expect(done, const Right<Failure, String>('9001'));
      expect(source.accepted, {'o1': '12345'});
      await cubit.close();
    });

    testWidgets('a request is written from the home card and sent', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final RequestsMockDataSource source =
          getIt<RequestsRemoteDataSource>() as RequestsMockDataSource;

      await tester.pumpWidget(const HettaApp());
      await tester.pump(const Duration(milliseconds: 650));
      await tester.pumpAndSettle();
      final Finder card = find.text('Order anything');
      await tester.scrollUntilVisible(
        card,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();

      // The first visit explains how it works, once.
      expect(find.text('How "order anything" works'), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(getIt<LocalStorage>().getRequestIntroSeen(), isTrue);

      await tester.tap(find.text('Market'));
      await tester.enterText(find.byType(TextField), '2 kg of oranges');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Where to buy or pick it up'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Where to buy or pick it up'));
      await tester.pumpAndSettle();
      expect(find.text("Grandma's House"), findsNothing);
      expect(find.text('Pick a place on the map'), findsOneWidget);
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('To'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('To'));
      await tester.pumpAndSettle();
      expect(find.text('Choose another place on the map'), findsOneWidget);
      await tester.tap(find.text('Work'));
      await tester.pumpAndSettle();

      // The payment choices sit at the end of the form: a private order is
      // paid in cash, since the rider pays the shop up front.
      await tester.drag(find.byType(ListView).last, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Cash on Delivery'));
      await tester.pumpAndSettle();
      expect(find.text('Visa / Mastercard'), findsNothing);
      await tester.tap(find.text('Cash on Delivery'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Place the order'));
      await tester.pumpAndSettle();

      final RequestDraft draft = source.created.single;
      expect(draft.kind, RequestKind.market);
      expect(draft.description, '2 kg of oranges');
      expect(draft.pickup.label, startsWith('Home'));
      expect(draft.addressId, 'work');
      expect(draft.paymentMethodId, 'cash');
      // It is an order now: its page opens, to follow it like any other.
      expect(find.text('Order Details'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  testWidgets('the transfer sheet waits for a reference', (tester) async {
    String? result = 'untouched';
    await pumpLocalized(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await TransferReferenceSheet.show(
            context,
            method: const PaymentMethod(
              id: 'instapay',
              type: PaymentMethodType.instapay,
              account: 'hetta@instapay',
            ),
            totalInPiasters: 7000,
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('hetta@instapay'), findsOneWidget);
    // No reference yet: the button does nothing.
    await tester.tap(find.text('Accept and send'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('hetta@instapay'), findsOneWidget, reason: 'disabled');
    await tester.enterText(find.byType(TextField), 'TX-5521');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept and send'));
    await tester.pumpAndSettle();
    expect(result, 'TX-5521');
  });
}
