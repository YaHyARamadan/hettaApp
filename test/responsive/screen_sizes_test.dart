import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_dependencies.dart';

/// The main tabs on the smallest phones in use, a common phone and a large
/// one: nothing may overflow. Every layout error is collected and printed
/// with the widget that caused it.
void main() {
  const List<Size> phones = [Size(320, 568), Size(360, 740), Size(430, 932)];

  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    await configureTestDependencies(signedIn: true);
  });

  tearDown(getIt.reset);

  for (final Size phone in phones) {
    testWidgets(
      'the customer tabs fit a ${phone.width.toInt()}x${phone.height.toInt()} '
      'phone',
      (tester) async {
        tester.view.physicalSize = phone * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        final List<String> errors = [];
        final FlutterExceptionHandler? previous = FlutterError.onError;
        FlutterError.onError = (details) =>
            errors.add(details.toString().split('\n').take(40).join('\n'));

        try {
          await tester.pumpWidget(const HettaApp());
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();
          for (final String tab in ['Categories', 'Orders', 'Profile']) {
            final int before = errors.length;
            await tester.tap(find.text(tab).last);
            await tester.pump(const Duration(milliseconds: 500));
            await tester.pumpAndSettle();
            if (errors.length > before) errors.add('^ after opening $tab');
          }
        } finally {
          FlutterError.onError = previous;
        }
        expect(
          errors,
          isEmpty,
          reason: errors.join(r'''
---
'''),
        );
      },
    );
  }
}
