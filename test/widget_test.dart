import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/presentation/locale_cubit.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_dependencies.dart';

void main() {
  setUp(() async {
    // The app opens on home only once the onboarding has been seen.
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    await configureTestDependencies();
  });

  tearDown(getIt.reset);

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const HettaApp());
    await tester.pumpAndSettle();
  }

  testWidgets('starts on login in English after onboarding', (tester) async {
    await pumpApp(tester);

    expect(find.text('Welcome to Hetta'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold))),
      TextDirection.ltr,
    );
  });

  testWidgets('uses the locale saved by the user', (tester) async {
    await getIt<LocaleCubit>().choose('ar');

    await pumpApp(tester);

    expect(find.text('أهلاً بيك في حتة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold))),
      TextDirection.rtl,
    );
  });

  testWidgets(
    'the language switch on login turns the app Arabic and keeps it',
    (tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();

      expect(find.text('أهلاً بيك في حتة'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(Scaffold))),
        TextDirection.rtl,
      );
      expect(getIt<LocalStorage>().getLocale(), 'ar');

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Hetta'), findsOneWidget);
    },
  );

  testWidgets('falls back to Arabic for an unsupported device locale', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await pumpApp(tester);

    expect(find.text('أهلاً بيك في حتة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold))),
      TextDirection.rtl,
    );
  });
}
