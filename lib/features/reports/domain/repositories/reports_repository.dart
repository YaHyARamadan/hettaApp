import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';

/// Customers see their own reports; customer service and admins see all.
abstract interface class ReportsRepository {
  Future<Either<Failure, List<Report>>> list();

  /// Opens a report with its first message; returns the report id.
  Future<Either<Failure, String>> open({
    required String subject,
    required String body,
    String? orderId,
  });

  Stream<Either<Failure, List<ReportMessage>>> watch(String reportId);

  Future<Either<Failure, Unit>> reply(String reportId, String body);

  /// Staff only.
  Future<Either<Failure, Unit>> setStatus(String reportId, ReportStatus status);
}
