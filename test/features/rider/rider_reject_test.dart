import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/domain/entities/rider_board.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/rider_open_order_card.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_localized.dart';
import '../../helpers/test_dependencies.dart';

/// Closes the board and lets the snack bar and timers run out.
Future<void> _finish(WidgetTester tester, RiderOrdersCubit cubit) async {
  await cubit.close();
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    await configureTestDependencies(signedIn: true);
  });
  tearDown(getIt.reset);

  Future<RiderOrdersCubit> pumpCard(WidgetTester tester, String id) async {
    final RiderOrdersCubit cubit = getIt<RiderOrdersCubit>();
    await cubit.load();
    final StaffOrder order = (cubit.state as Loaded<RiderBoard>).data.available
        .firstWhere((o) => o.id == id);
    await pumpLocalized(
      tester,
      BlocProvider<RiderOrdersCubit>.value(
        value: cubit,
        child: Scaffold(
          body: SingleChildScrollView(child: RiderOpenOrderCard(order: order)),
        ),
      ),
    );
    return cubit;
  }

  testWidgets('a private order can be rejected from the list', (tester) async {
    final RiderOrdersCubit cubit = await pumpCard(tester, '107');
    await tester.tap(find.text('Reject order'));
    await tester.pumpAndSettle();
    expect(find.text('Reject this private order?'), findsOneWidget);
    // The dialog's own button confirms it.
    await tester.tap(find.text('Reject order').last);
    await tester.pumpAndSettle();
    final RiderBoard board = (cubit.state as Loaded<RiderBoard>).data;
    expect(board.available.any((o) => o.id == '107'), isFalse);
    expect(find.text('Order rejected'), findsOneWidget);
    await _finish(tester, cubit);
  });

  testWidgets('a plain order has no reject button on its card', (tester) async {
    final RiderOrdersCubit cubit = await pumpCard(tester, '101');
    expect(find.text('Reject order'), findsNothing);
    await _finish(tester, cubit);
  });
}
