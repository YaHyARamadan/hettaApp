import 'package:flutter_test/flutter_test.dart';
import 'package:hatta/app.dart';
import 'package:hatta/core/di/injection_container.dart';
import 'package:hatta/core/storage/local_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  tearDown(getIt.reset);

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const HettaApp());
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the home placeholder in English', (tester) async {
    await pumpApp(tester);

    expect(find.text('Hetta'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold))),
      TextDirection.ltr,
    );
  });

  testWidgets('uses the locale saved by the user', (tester) async {
    await getIt<LocalStorage>().setLocale('ar');

    await pumpApp(tester);

    expect(find.text('حتة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold))),
      TextDirection.rtl,
    );
  });

  testWidgets('falls back to Arabic for an unsupported device locale', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await pumpApp(tester);

    expect(find.text('حتة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold))),
      TextDirection.rtl,
    );
  });
}
