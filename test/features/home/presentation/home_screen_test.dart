import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/storage/secure_storage.dart';
import 'package:hetta/core/theme/app_theme.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/domain/repositories/home_repository.dart';
import 'package:hetta/features/home/domain/usecases/get_home_usecase.dart';
import 'package:hetta/features/home/presentation/cubit/home_cubit.dart';
import 'package:hetta/features/home/presentation/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fpdart/fpdart.dart';

final class _MemorySecureStorage extends SecureStorage {}

final class _FailingHomeRepository implements HomeRepository {
  @override
  Future<Either<Failure, HomeContent>> getHome({
    required String languageCode,
  }) async => const Left(ServerFailure('failed'));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    await configureDependencies(
      hasAccessToken: true,
      secureStorage: _MemorySecureStorage(),
    );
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
    expect(find.text('Special Offers'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -420));
    await tester.pumpAndSettle();
    expect(find.text('Popular Now'), findsOneWidget);
    expect(find.text('EGP 20'), findsOneWidget);
    expect(find.text('EGP 15'), findsOneWidget);
  });

  testWidgets('bottom navigation switches to the categories tab', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.text('Categories').last);
    await tester.pumpAndSettle();

    expect(find.text('Find what you need'), findsOneWidget);
    expect(find.text('Special Offers'), findsOneWidget);
  });

  testWidgets('error state shows the retry action', (tester) async {
    final HomeCubit cubit = HomeCubit(GetHomeUseCase(_FailingHomeRepository()));
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeScreen(homeCubit: cubit),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsOneWidget);
  });
}
