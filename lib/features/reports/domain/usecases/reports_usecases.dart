import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/reports/domain/entities/money_decision.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';
import 'package:hetta/features/reports/domain/repositories/reports_repository.dart';

class GetReportsUseCase {
  const GetReportsUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Either<Failure, List<Report>>> call() => _repository.list();
}

class OpenReportUseCase {
  const OpenReportUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Either<Failure, String>> call({
    required String subject,
    required String body,
    String? orderId,
  }) {
    if (subject.trim().isEmpty || body.trim().isEmpty) {
      return Future.value(const Left(ValidationFailure('Subject and text.')));
    }
    return _repository.open(
      subject: subject.trim(),
      body: body.trim(),
      orderId: orderId,
    );
  }
}

class WatchReportUseCase {
  const WatchReportUseCase(this._repository);

  final ReportsRepository _repository;

  Stream<Either<Failure, List<ReportMessage>>> call(String reportId) =>
      _repository.watch(reportId);
}

class ReplyToReportUseCase {
  const ReplyToReportUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Either<Failure, Unit>> call(String reportId, String body) {
    if (body.trim().isEmpty) {
      return Future.value(const Left(ValidationFailure('Empty message.')));
    }
    return _repository.reply(reportId, body.trim());
  }
}

class SetReportStatusUseCase {
  const SetReportStatusUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Either<Failure, Unit>> call(String reportId, ReportStatus status) =>
      _repository.setStatus(reportId, status);
}

/// The most a single report can claim or refund: 1,000,000 EGP.
const int maxReportPiasters = 100000000;

class OpenOrderProblemUseCase {
  const OpenOrderProblemUseCase(this._repository);

  final ReportsRepository _repository;

  /// At least this much text, so customer service knows what happened.
  static const int minLength = 5;

  Future<Either<Failure, String>> call({
    required String orderId,
    required String body,
    ReportPhoto? photo,
  }) {
    if (body.trim().length < minLength) {
      return Future.value(const Left(ValidationFailure('What happened.')));
    }
    return _repository.openOrderProblem(
      orderId: orderId,
      body: body.trim(),
      photo: photo,
    );
  }
}

/// The most customer service may give on one report: 500 EGP (the server
/// also caps it at the order's total).
const int maxCreditPiasters = 50000;

class GiveCreditUseCase {
  const GiveCreditUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Either<Failure, Unit>> call(String reportId, int amountInPiasters) {
    if (amountInPiasters < 100 || amountInPiasters > maxCreditPiasters) {
      return Future.value(const Left(ValidationFailure('Amount.')));
    }
    return _repository.giveCredit(reportId, amountInPiasters: amountInPiasters);
  }
}

class SendDiscountCodeUseCase {
  const SendDiscountCodeUseCase(this._repository);

  final ReportsRepository _repository;

  static const List<int> percents = [10, 15, 20, 25, 50];

  Future<Either<Failure, String>> call(String reportId, int percentOff) {
    if (percentOff < 5 || percentOff > 50) {
      return Future.value(const Left(ValidationFailure('Percent.')));
    }
    return _repository.sendCode(reportId, percentOff: percentOff);
  }
}

class DecideMoneyReportUseCase {
  const DecideMoneyReportUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Either<Failure, Unit>> call(String reportId, MoneyDecision decision) {
    if (decision.refundInPiasters < 0 ||
        decision.refundInPiasters > maxReportPiasters) {
      return Future.value(const Left(ValidationFailure('Amount.')));
    }
    return _repository.decide(reportId, decision);
  }
}

class GetEvidenceReportUseCase {
  const GetEvidenceReportUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Either<Failure, String>> call(String reportId) =>
      _repository.evidence(reportId);
}
