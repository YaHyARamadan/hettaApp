import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/theme/app_illustrations.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_localized.dart';

void main() {
  group('AppErrorView', () {
    testWidgets('a network failure reads "No Internet Connection"', (
      tester,
    ) async {
      await pumpLocalized(
        tester,
        Scaffold(
          body: AppErrorView(
            failure: const NetworkFailure('offline'),
            onRetry: () {},
          ),
        ),
      );

      expect(find.text('No Internet Connection'), findsOneWidget);
      expect(
        find.text('Check your internet connection and try again.'),
        findsOneWidget,
      );
    });

    testWidgets('any other failure reads "Something went wrong!"', (
      tester,
    ) async {
      await pumpLocalized(
        tester,
        Scaffold(
          body: AppErrorView(
            failure: const ServerFailure('boom'),
            onRetry: () {},
          ),
        ),
      );

      expect(find.text('Something went wrong!'), findsOneWidget);
      expect(find.text('No Internet Connection'), findsNothing);
    });

    testWidgets('retry calls back', (tester) async {
      int retries = 0;
      await pumpLocalized(
        tester,
        Scaffold(
          body: AppErrorView(
            failure: const ServerFailure('boom'),
            onRetry: () => retries++,
          ),
        ),
      );

      await tester.tap(find.text('Try again'));

      expect(retries, 1);
    });

    testWidgets('a screen can give its own text', (tester) async {
      await pumpLocalized(
        tester,
        Scaffold(
          body: AppErrorView(
            message: 'Custom text',
            retryLabel: 'Again',
            onRetry: () {},
          ),
        ),
      );

      expect(find.text('Custom text'), findsOneWidget);
      expect(find.text('Again'), findsOneWidget);
    });
  });

  group('AppEmptyView', () {
    testWidgets('shows an illustration, a title, the text and the action', (
      tester,
    ) async {
      bool acted = false;
      await pumpLocalized(
        tester,
        Scaffold(
          body: AppEmptyView(
            imageAsset: AppIllustrations.emptyBox,
            title: 'No Favorites Yet',
            message: 'Save your favorite items for later.',
            actionLabel: 'Browse Items',
            onAction: () => acted = true,
          ),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('No Favorites Yet'), findsOneWidget);
      expect(find.text('Save your favorite items for later.'), findsOneWidget);

      await tester.tap(find.text('Browse Items'));
      expect(acted, isTrue);
    });
  });

  group('AppConfirmDialog', () {
    Future<void> open(WidgetTester tester, ValueSetter<bool> onResult) async {
      await pumpLocalized(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => onResult(
                await AppConfirmDialog.show(
                  context,
                  title: 'Delete?',
                  message: 'This cannot be undone.',
                  confirmLabel: 'Delete',
                  destructive: true,
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('confirming returns true', (tester) async {
      bool? result;
      await open(tester, (value) => result = value);

      expect(find.text('Delete?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
    });

    testWidgets('cancelling returns false', (tester) async {
      bool? result;
      await open(tester, (value) => result = value);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(result, isFalse);
    });
  });

  group('AppSnackBar', () {
    Future<void> show(
      WidgetTester tester,
      void Function(BuildContext context) action,
    ) async {
      await pumpLocalized(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => action(context),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('shows the message', (tester) async {
      await show(tester, (context) => AppSnackBar.success(context, 'Saved!'));

      expect(find.text('Saved!'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });

    testWidgets('an error shows a cross', (tester) async {
      await show(tester, (context) => AppSnackBar.error(context, 'Failed'));

      expect(find.text('Failed'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    });

    testWidgets('an action such as Undo calls back', (tester) async {
      bool undone = false;
      await show(
        tester,
        (context) => AppSnackBar.show(
          context,
          'Removed from cart',
          actionLabel: 'Undo',
          onAction: () => undone = true,
        ),
      );

      await tester.tap(find.text('Undo'));

      expect(undone, isTrue);
    });

    testWidgets('a new toast replaces the one on screen', (tester) async {
      await show(tester, (context) {
        AppSnackBar.info(context, 'First');
        AppSnackBar.info(context, 'Second');
      });

      expect(find.text('Second'), findsOneWidget);
      expect(find.text('First'), findsNothing);
    });
  });
}
