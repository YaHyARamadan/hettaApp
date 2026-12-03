import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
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
