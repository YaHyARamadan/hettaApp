import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_theme.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/domain/repositories/home_repository.dart';
import 'package:hetta/features/home/domain/usecases/get_home_usecase.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_cubit.dart';
import 'package:hetta/features/home/presentation/home/home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fpdart/fpdart.dart';

import '../../../helpers/test_dependencies.dart';

final class _FailingHomeRepository implements HomeRepository {
  @override
  Future<Either<Failure, HomeContent>> getHome({
    required String languageCode,
  }) async => const Left(ServerFailure('failed'));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    await configureTestDependencies(signedIn: true);
  });

  tearDown(getIt.reset);

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(const HettaApp());
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();
  }

  testWidgets('loaded state shows sections and Latin prices', (tester) async {
    await pumpHome(tester);

    expect(find.text('HETTA'), findsOneWidget);
    expect(find.text('Order anything'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Special Offers'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Popular Now'), findsOneWidget);
    // The first two popular products of the shared mock catalog.
    expect(find.text('EGP 120'), findsOneWidget);
    expect(find.text('EGP 150'), findsOneWidget);
  });

  testWidgets('bottom navigation switches to the categories tab', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.text('Categories').last);
    // The categories load through a cubit with a short mock delay.
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(find.text('Find what you need'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
  });

  testWidgets('error state shows the retry action', (tester) async {
    final HomeCubit cubit = HomeCubit(GetHomeUseCase(_FailingHomeRepository()));
    addTearDown(cubit.close);

    await tester.pumpWidget(
      // The cart icon reads the app-wide cart, which the app provides above
      // the router.
      BlocProvider<CartCubit>.value(
        value: getIt<CartCubit>(),
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeScreen(homeCubit: cubit),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsOneWidget);
  });
}
