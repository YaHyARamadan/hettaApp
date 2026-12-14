import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/account_tile.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/grant_credit_sheet.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/domain/usecases/reports_usecases.dart';
import 'package:hetta/features/reports/presentation/evidence_report/cubit/evidence_report_cubit.dart';
import 'package:hetta/features/reports/presentation/evidence_report/widgets/evidence_report_sheet.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_cubit.dart';
import 'package:hetta/features/reports/presentation/report_thread/widgets/money_decision_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../features/reports/reports_usecases_test.dart'
    show RecordingReportsRepository;
import '../helpers/pump_localized.dart';

/// The admin's trust screens on the narrowest phone, in both languages,
/// with long names: nothing may overflow.
void main() {
  final ManagedAccount account = ManagedAccount(
    id: 'a1',
    email: 'a.very.long.customer.email.address@example.com',
    fullName: 'عبد الرحمن محمد عبد العزيز السيد',
    phone: '01000000000',
    role: 'rider',
    status: AccountStatus.suspended,
    createdAt: DateTime(2026, 1, 1),
    statusReason: 'Report #12: kept the customer transfer',
    orders: 1234,
    creditInPiasters: 1234567,
    reports: 3,
  );
  final Report report = Report(
    id: '12',
    subject: 'Money report · order #12354',
    status: ReportStatus.open,
    updatedAt: DateTime(2026, 1, 1),
    orderId: '12354',
    isMoney: true,
    riderName: 'عبد الرحمن محمد',
    riderPhone: '01000000000',
    claimedInPiasters: 125050,
  );

  Future<List<String>> collectErrors(
    WidgetTester tester,
    Future<void> Function() body,
  ) async {
    tester.view.physicalSize = const Size(320, 568) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final List<String> errors = [];
    final FlutterExceptionHandler? previous = FlutterError.onError;
    FlutterError.onError = (details) =>
        errors.add(details.toString().split('\n').take(30).join('\n'));
    try {
      await body();
    } finally {
      FlutterError.onError = previous;
    }
    return errors;
  }

  for (final Locale locale in const [Locale('ar'), Locale('en')]) {
    testWidgets(
      'the money decision sheet fits 320px in ${locale.languageCode}',
      (tester) async {
        final repository = RecordingReportsRepository();
        final cubit = ReportThreadCubit(
          WatchReportUseCase(repository),
          ReplyToReportUseCase(repository),
          SetReportStatusUseCase(repository),
          DecideMoneyReportUseCase(repository),
        );
        addTearDown(cubit.close);
        final List<String> errors = await collectErrors(tester, () async {
          await pumpLocalized(
            tester,
            BlocProvider.value(
              value: cubit,
              child: Scaffold(body: MoneyDecisionSheet(report: report)),
            ),
            locale: locale,
          );
        });
        expect(errors, isEmpty, reason: errors.join('\n---\n'));
        expect(find.text('1250.5'), findsOneWidget);
      },
    );

    testWidgets('the case file sheet fits 320px in ${locale.languageCode}', (
      tester,
    ) async {
      final cubit = EvidenceReportCubit(
        GetEvidenceReportUseCase(RecordingReportsRepository()),
        '12',
      );
      addTearDown(cubit.close);
      await cubit.load();
      final List<String> errors = await collectErrors(tester, () async {
        await pumpLocalized(
          tester,
          BlocProvider.value(
            value: cubit,
            child: const Scaffold(body: EvidenceReportSheet()),
          ),
          locale: locale,
        );
      });
      expect(errors, isEmpty, reason: errors.join(' | '));
      expect(find.textContaining('HETTA'), findsOneWidget);
    });

    testWidgets('the credit sheet and account tile fit 320px in '
        '${locale.languageCode}', (tester) async {
      final List<String> errors = await collectErrors(tester, () async {
        await pumpLocalized(
          tester,
          Scaffold(
            body: ListView(
              children: [
                AccountTile(account: account, onTap: () {}),
                GrantCreditSheet(account: account),
              ],
            ),
          ),
          locale: locale,
        );
      });
      expect(errors, isEmpty, reason: errors.join('\n---\n'));
    });
  }
}
