import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/data/datasources/admin_order_datasource.dart';
import 'package:hetta/features/admin/data/models/order_file_model.dart';
import 'package:hetta/features/admin/domain/entities/order_chat_line.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/features/admin/domain/entities/team_member.dart';
import 'package:hetta/features/admin/domain/entities/wallet_settings.dart';
import 'package:hetta/features/admin/domain/repositories/admin_order_repository.dart';
import 'package:hetta/features/admin/domain/usecases/admin_order_usecases.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/team_member_tile.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/wallet_settings_sheet.dart';
import 'package:hetta/features/admin/presentation/admin_order/admin_order_screen.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/price_change.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/admin_order_fake.dart';
import '../../helpers/pump_localized.dart';
import '../../helpers/test_dependencies.dart';

final class _Repo implements AdminOrderRepository {
  String? cancelled;

  @override
  Future<Either<Failure, Unit>> cancel(String orderId, String reason) async {
    cancelled = reason;
    return const Right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('the order file', () {
    test('reads the admin_order_details answer', () {
      final OrderFile file = OrderFileModel.fromJson(sampleOrderFileJson());
      expect(file.id, '12345');
      expect(file.status, OrderStatus.onTheWay);
      expect(file.isOpen, isTrue);
      expect(file.customer.phone, '01012345678');
      expect(file.rider!.averageRating, 4.6);
      expect(file.rider!.ratings, 12);
      expect(file.items.single.note, 'No onions');
      expect(file.creditInPiasters, 1000);
      expect(file.distanceKm, 3.4);
      expect(file.storeNameAr, 'حتة جريل');
      expect(file.isRequest, isFalse);
      expect(file.chat.map((l) => l.side), [
        ChatSide.customer,
        ChatSide.rider,
        ChatSide.rider,
      ]);
      expect(file.chat[1].step, RiderStep.pickedUp);
      expect(file.chat[2].price!.status, PriceChangeStatus.declined);
      expect(file.chat[2].price!.reason, 'Bigger bread');
      expect(file.timeline!.length, 2);
    });

    test('a manager gets no timeline', () {
      final OrderFile file = OrderFileModel.fromJson(
        sampleOrderFileJson(forManager: true),
      );
      expect(file.timeline, isNull);
    });

    test('a cancel needs a reason the customer can read', () async {
      final _Repo repo = _Repo();
      final CancelOrderUseCase cancel = CancelOrderUseCase(repo);
      expect((await cancel('1', ' x ')).isLeft(), isTrue);
      expect(repo.cancelled, isNull);
      expect((await cancel('1', '  Customer called  ')).isRight(), isTrue);
      expect(repo.cancelled, 'Customer called');
    });
  });

  group('the order page', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      await configureTestDependencies(signedIn: true);
    });
    tearDown(getIt.reset);

    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 2600) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await pumpLocalized(tester, const AdminOrderScreen(orderId: '12345'));
    }

    testWidgets('shows the people, the order, the money, the chat and the '
        'timeline', (tester) async {
      await open(tester);
      expect(find.text('Order #12345'), findsOneWidget);
      expect(find.text('Yahya Ramadan'), findsOneWidget);
      expect(find.text('Omar Said'), findsOneWidget);
      expect(find.text('Rating 4.6 from 12 customers'), findsOneWidget);
      expect(find.text('Buy from: Hetta Grill'), findsOneWidget);
      expect(find.text('Classic Burger'), findsOneWidget);
      expect(find.text('No onions'), findsOneWidget);
      expect(find.text('Hetta credit'), findsOneWidget);
      expect(find.text('Chat (3)'), findsOneWidget);
      expect(find.text('Please ring twice'), findsOneWidget);
      expect(find.textContaining('The customer declined'), findsOneWidget);
      expect(find.text('Timeline'), findsOneWidget);
      expect(find.text('taken by Omar Said'), findsOneWidget);
    });

    testWidgets('the admin cancels it with a reason', (tester) async {
      final AdminOrderMockDataSource source =
          getIt<AdminOrderDataSource>() as AdminOrderMockDataSource;
      await open(tester);
      await tester.tap(find.text('Cancel the order'));
      await tester.pumpAndSettle();
      // A one-letter reason can't be sent.
      await tester.enterText(find.byType(TextField), 'x');
      await tester.pump();
      final Finder confirm = find.widgetWithText(
        FilledButton,
        'Cancel the order',
      );
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'The customer called us');
      await tester.pump();
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(source.cancelledFor, 'The customer called us');
      expect(find.text('Order updated'), findsOneWidget);
      expect(
        find.text('cancelled by Hetta: The customer called us'),
        findsOneWidget,
      );
      // Closed: nothing left to cancel.
      expect(find.text('Cancel the order'), findsNothing);
    });

    testWidgets('a manager sees the order without the timeline', (
      tester,
    ) async {
      getIt.registerLazySingleton<AdminOrderDataSource>(
        () => AdminOrderMockDataSource(forManager: true),
      );
      await open(tester);
      expect(find.text('Yahya Ramadan'), findsOneWidget);
      expect(find.text('Timeline'), findsNothing);
    });
  });

  group('wallet rules', () {
    test('the limit is a debt and the days are bounded', () {
      expect(const WalletSettings().isValid, isTrue);
      expect(const WalletSettings(minBalanceInPiasters: 0).isValid, isTrue);
      expect(const WalletSettings(minBalanceInPiasters: 500).isValid, isFalse);
      expect(const WalletSettings(withdrawalDays: -1).isValid, isFalse);
      expect(const WalletSettings(withdrawalDays: 91).isValid, isFalse);
    });

    testWidgets('the admin types the debt as a positive amount', (
      tester,
    ) async {
      WalletSettings? saved;
      await pumpLocalized(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => saved = await WalletSettingsSheet.show(
                context,
                const WalletSettings(),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, '100'), findsOneWidget);
      expect(find.widgetWithText(TextField, '7'), findsOneWidget);

      // 100 days is too long: refused.
      await tester.enterText(find.widgetWithText(TextField, '7'), '100');
      await tester.tap(find.text('Save the wallet rules'));
      await tester.pumpAndSettle();
      expect(saved, isNull);

      await tester.enterText(
        find.widgetWithText(TextField, '100').first,
        '150',
      );
      await tester.enterText(find.widgetWithText(TextField, '100'), '٣');
      await tester.tap(find.text('Save the wallet rules'));
      await tester.pumpAndSettle();
      expect(
        saved,
        const WalletSettings(minBalanceInPiasters: -15000, withdrawalDays: 3),
      );
    });
  });

  testWidgets('the super admin has no role menu', (tester) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: Column(
          children: [
            TeamMemberTile(
              member: const TeamMember(
                id: 'a1',
                email: 'owner@hetta.com',
                name: 'Owner',
                phone: '',
                role: UserRole.admin,
                isSuperAdmin: true,
              ),
              onRole: (_) {},
            ),
            TeamMemberTile(
              member: const TeamMember(
                id: 'a2',
                email: 'admin@hetta.com',
                name: 'Second admin',
                phone: '',
                role: UserRole.admin,
              ),
              onRole: (_) {},
            ),
          ],
        ),
      ),
    );
    expect(find.text('Super admin · owner@hetta.com'), findsOneWidget);
    expect(find.byType(PopupMenuButton<UserRole>), findsOneWidget);
  });
}
