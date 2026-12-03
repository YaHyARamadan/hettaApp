import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  setUp(() async {
    // Nothing saved yet, so the onboarding has not been seen.
    SharedPreferences.setMockInitialValues({});
    await configureTestDependencies();
  });

  tearDown(getIt.reset);

  testWidgets('Next moves through the pages and the last one ends the flow', (
    tester,
  ) async {
    await tester.pumpWidget(const HettaApp());
    await tester.pumpAndSettle();

    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Get started'), findsNothing);
    final double buttonTop = tester.getTopLeft(find.byType(FilledButton)).dy;

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Faster delivery to your door'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('All your needs in one place'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    // Skip is hidden and can no longer be tapped, but it keeps its space, so
    // the button did not move.
    expect(find.text('Skip').hitTestable(), findsNothing);
    expect(tester.getTopLeft(find.byType(FilledButton)).dy, buttonTop);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(getIt<LocalStorage>().getOnboardingSeen(), isTrue);
    expect(find.text('Welcome to Hetta'), findsOneWidget);
  });
}
