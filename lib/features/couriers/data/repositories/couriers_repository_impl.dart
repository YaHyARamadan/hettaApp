import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/couriers/data/datasources/couriers_remote_datasource.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application_draft.dart';
import 'package:hetta/features/couriers/domain/repositories/couriers_repository.dart';

final class CouriersRepositoryImpl implements CouriersRepository {
  const CouriersRepositoryImpl(this._source);

  final CouriersRemoteDataSource _source;

  Future<Either<Failure, Unit>> _done(Future<void> Function() call) =>
      guardRequest(() async {
        await call();
        return unit;
      });

  @override
  Future<Either<Failure, CourierApplication?>> mine() =>
      guardRequest(_source.mine);

  @override
  Future<Either<Failure, String>> uploadPaper(
    Uint8List bytes, {
    required String extension,
  }) => guardRequest(() => _source.uploadPaper(bytes, extension));

  @override
  Future<Either<Failure, Unit>> submit(CourierApplicationDraft draft) =>
      _done(() => _source.submit(draft));

  @override
  Future<Either<Failure, List<CourierApplication>>> applications({
    required bool pending,
  }) => guardRequest(() => _source.applications(pending: pending));

  @override
  Future<Either<Failure, String>> paperLink(String path) =>
      guardRequest(() => _source.paperLink(path));

  @override
  Future<Either<Failure, Unit>> review(
    String applicationId, {
    required bool approve,
    String reason = '',
  }) => _done(() => _source.review(applicationId, approve, reason));
}
