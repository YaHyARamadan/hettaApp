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
    return Left(ServerFailure(exception.toString()));
  }
}
