import 'package:flutter/services.dart';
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
    // Categories in one row with no title, "See all" at its end; the only
    // "Categories" text is the bottom bar's tab.
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('See All'), findsWidgets);
    expect(find.text('Special Offers'), findsOneWidget);

    Future<void> reveal(String text) async {
      await tester.scrollUntilVisible(
        find.text(text),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
    }

    // Top to bottom: "order anything", the products behind tabs (popular,
    // on sale), coupons, places near the customer.
    await reveal('Order anything');
    await reveal('Popular Now');
    expect(find.text('On sale'), findsOneWidget);
    // The burger is on sale: the new price, the old one struck through.
    expect(find.text('EGP 120'), findsWidgets);
    expect(find.text('EGP 150'), findsWidgets);
    await reveal('Coupons for you');
    expect(find.text('HETTA20'), findsOneWidget);
    expect(find.text('50% off delivery'), findsOneWidget);
    await reveal('Restaurants and shops near you');
    expect(find.text('Hetta Grill'), findsOneWidget);
    expect(find.text('EGP 350 for two'), findsOneWidget);
  });

  testWidgets('a coupon is copied with one tap', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpHome(tester);
    await tester.scrollUntilVisible(
      find.text('HETTA20'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('HETTA20'));
    await tester.pumpAndSettle();

    expect(copied, 'HETTA20');
    expect(find.text('Code copied. Paste it in the cart.'), findsOneWidget);
  });

  testWidgets('"See all" on the categories row opens all categories', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.text('See All').first);
    // The categories load through a cubit with a short mock delay.
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    // The page's title and the bottom bar's tab.
    expect(find.text('Categories'), findsNWidgets(2));
    // The small card in the grid, and its tab over the products.
    expect(find.text('Groceries'), findsNWidgets(2));
    await tester.ensureVisible(find.text('Groceries').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Groceries').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Milk'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Milk'), findsOneWidget);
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
