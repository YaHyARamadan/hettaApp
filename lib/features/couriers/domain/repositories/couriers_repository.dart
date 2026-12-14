import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application_draft.dart';

abstract interface class CouriersRepository {
  /// The signed-in customer's latest application, or null before any.
  Future<Either<Failure, CourierApplication?>> mine();

  /// Stores a picture of a paper in the applicant's private folder and
  /// gives back its path.
  Future<Either<Failure, String>> uploadPaper(
    Uint8List bytes, {
    required String extension,
  });

  Future<Either<Failure, Unit>> submit(CourierApplicationDraft draft);

  /// The main admin's list: those waiting for a decision, or the decided.
  Future<Either<Failure, List<CourierApplication>>> applications({
    required bool pending,
  });

  /// A link to a paper's picture that works for a few minutes.
  Future<Either<Failure, String>> paperLink(String path);

  Future<Either<Failure, Unit>> review(
    String applicationId, {
    required bool approve,
    String reason = '',
  });
}
