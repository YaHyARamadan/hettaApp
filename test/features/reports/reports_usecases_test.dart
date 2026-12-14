import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/reports/domain/entities/money_decision.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';
import 'package:hetta/features/reports/domain/repositories/reports_repository.dart';
import 'package:hetta/features/reports/domain/usecases/reports_usecases.dart';

final class RecordingReportsRepository implements ReportsRepository {
  final List<String> calls = [];

  @override
  Future<Either<Failure, String>> openOrderProblem({
    required String orderId,
    required String body,
    ReportPhoto? photo,
  }) async {
    calls.add('problem:$orderId:${photo?.extension ?? '-'}');
    return const Right('7');
  }

  @override
  Future<Either<Failure, Unit>> giveCredit(
    String reportId, {
    required int amountInPiasters,
  }) async {
    calls.add('credit:$reportId:$amountInPiasters');
    return const Right(unit);
  }

  @override
  Future<Either<Failure, String>> sendCode(
    String reportId, {
    required int percentOff,
  }) async {
    calls.add('code:$reportId:$percentOff');
    return const Right('SORRYAB12CD');
  }

  @override
  Future<Either<Failure, Unit>> decide(
    String reportId,
    MoneyDecision decision,
  ) async {
    calls.add(
      'decide:$reportId:${decision.refundInPiasters}:'
      '${decision.chargeRider}:${decision.riderAction.wire}',
    );
    return const Right(unit);
  }

  @override
  Future<Either<Failure, String>> evidence(String reportId) async {
    calls.add('evidence:$reportId');
    return const Right('HETTA - MONEY REPORT #');
  }

  @override
  Future<Either<Failure, List<Report>>> list() async => const Right([]);

  @override
  Future<Either<Failure, String>> open({
    required String subject,
    required String body,
    String? orderId,
  }) async => const Right('1');

  @override
  Future<Either<Failure, Unit>> reply(String reportId, String body) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> setStatus(
    String reportId,
    ReportStatus status,
  ) async => const Right(unit);

  @override
  Stream<Either<Failure, List<ReportMessage>>> watch(String reportId) =>
      const Stream.empty();
}

void main() {
  late RecordingReportsRepository repository;

  setUp(() => repository = RecordingReportsRepository());

  test('an order problem needs a few words', () async {
    final OpenOrderProblemUseCase open = OpenOrderProblemUseCase(repository);
    expect((await open(orderId: '9', body: ' no ')).isLeft(), isTrue);
    expect(repository.calls, isEmpty);
  });

  test('an order problem reaches the server with its screenshot', () async {
    final result = await OpenOrderProblemUseCase(repository)(
      orderId: '9',
      body: '  The fries were missing  ',
      photo: ReportPhoto(bytes: Uint8List(4), extension: 'jpg'),
    );
    expect(result.getRight().toNullable(), '7');
    expect(repository.calls, ['problem:9:jpg']);
  });

  test('credit stays between 1 and 500 EGP', () async {
    final GiveCreditUseCase give = GiveCreditUseCase(repository);
    expect((await give('7', 50)).isLeft(), isTrue);
    expect((await give('7', maxCreditPiasters + 1)).isLeft(), isTrue);
    expect((await give('7', 5000)).isRight(), isTrue);
    expect(repository.calls, ['credit:7:5000']);
  });

  test('a discount code is 5 to 50 percent and comes back', () async {
    final SendDiscountCodeUseCase send = SendDiscountCodeUseCase(repository);
    expect((await send('7', 80)).isLeft(), isTrue);
    expect((await send('7', 20)).getRight().toNullable(), 'SORRYAB12CD');
    expect(repository.calls, ['code:7:20']);
  });

  test('the decision carries refund, charge and account action', () async {
    await DecideMoneyReportUseCase(repository)(
      '7',
      const MoneyDecision(
        refundInPiasters: 25000,
        chargeRider: true,
        riderAction: RiderAction.ban,
      ),
    );
    expect(repository.calls, ['decide:7:25000:true:ban']);
  });

  test('a negative refund is refused', () async {
    final result = await DecideMoneyReportUseCase(repository)(
      '7',
      const MoneyDecision(
        refundInPiasters: -1,
        chargeRider: false,
        riderAction: RiderAction.none,
      ),
    );
    expect(result.isLeft(), isTrue);
  });

  test('the case file goes to the report the staff opened', () async {
    final repository = RecordingReportsRepository();
    final result = await GetEvidenceReportUseCase(repository)('42');
    expect(result.getOrElse((_) => ''), startsWith('HETTA'));
    expect(repository.calls, ['evidence:42']);
  });
}
