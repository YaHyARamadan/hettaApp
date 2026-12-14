import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/reports/data/datasources/reports_remote_datasource.dart';
import 'package:hetta/features/reports/domain/entities/money_decision.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';
import 'package:hetta/features/reports/domain/repositories/reports_repository.dart';

final class ReportsRepositoryImpl implements ReportsRepository {
  const ReportsRepositoryImpl(this._source);

  final ReportsRemoteDataSource _source;

  @override
  Future<Either<Failure, List<Report>>> list() => guardRequest(_source.list);

  @override
  Future<Either<Failure, String>> open({
    required String subject,
    required String body,
    String? orderId,
  }) => guardRequest(() => _source.open(subject, body, orderId));

  @override
  Stream<Either<Failure, List<ReportMessage>>> watch(String reportId) => _source
      .watch(reportId)
      .map<Either<Failure, List<ReportMessage>>>(Right.new)
      .transform(
        StreamTransformer.fromHandlers(
          handleError: (error, stack, sink) =>
              sink.add(const Left(NetworkFailure('Connection lost.'))),
        ),
      );

  @override
  Future<Either<Failure, Unit>> reply(String reportId, String body) =>
      guardRequest(() async {
        await _source.reply(reportId, body);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> setStatus(
    String reportId,
    ReportStatus status,
  ) => guardRequest(() async {
    await _source.setStatus(reportId, status);
    return unit;
  });

  @override
  Future<Either<Failure, String>> openOrderProblem({
    required String orderId,
    required String body,
    ReportPhoto? photo,
  }) => guardRequest(() => _source.openOrderProblem(orderId, body, photo));

  @override
  Future<Either<Failure, Unit>> giveCredit(
    String reportId, {
    required int amountInPiasters,
  }) => guardRequest(() async {
    await _source.giveCredit(reportId, amountInPiasters);
    return unit;
  });

  @override
  Future<Either<Failure, String>> sendCode(
    String reportId, {
    required int percentOff,
  }) => guardRequest(() => _source.sendCode(reportId, percentOff));

  @override
  Future<Either<Failure, Unit>> decide(
    String reportId,
    MoneyDecision decision,
  ) => guardRequest(() async {
    await _source.decide(reportId, decision);
    return unit;
  });

  @override
  Future<Either<Failure, String>> evidence(String reportId) =>
      guardRequest(() => _source.evidence(reportId));
}
