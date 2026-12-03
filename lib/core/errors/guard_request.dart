import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/errors/failures.dart';

/// Runs a data-source call and turns any thrown exception into a [Failure],
/// so repositories don't repeat the same try/catch.
Future<Either<Failure, T>> guardRequest<T>(Future<T> Function() request) async {
  try {
    return Right(await request());
  } on AppException catch (exception) {
    return Left(exception.toFailure());
  } on FormatException catch (exception) {
    return Left(ServerFailure(exception.message));
  } catch (exception) {
    // Details stay in the debug console; a failure's message may be shown or
    // logged, so it never carries the raw exception text.
    debugPrint('guardRequest: $exception');
    return const Left(ServerFailure('Unexpected error.'));
  }
}
