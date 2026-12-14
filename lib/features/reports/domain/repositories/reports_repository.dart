import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/reports/domain/entities/money_decision.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';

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

  /// A problem with one of the customer's own orders, with an optional
  /// screenshot; the server adds the customer's and the order's details.
  /// Returns the report id (an open report on the order is reused).
  Future<Either<Failure, String>> openOrderProblem({
    required String orderId,
    required String body,
    ReportPhoto? photo,
  });

  /// Customer service: Hetta credit for the customer's next order.
  Future<Either<Failure, Unit>> giveCredit(
    String reportId, {
    required int amountInPiasters,
  });

  /// Customer service: a one-time discount code for that customer only;
  /// returns the code.
  Future<Either<Failure, String>> sendCode(
    String reportId, {
    required int percentOff,
  });

  /// Admin only.
  Future<Either<Failure, Unit>> decide(String reportId, MoneyDecision decision);

  /// Staff only: the plain-text case file for a money report, for the police.
  Future<Either<Failure, String>> evidence(String reportId);
}
