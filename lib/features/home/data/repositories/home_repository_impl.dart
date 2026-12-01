import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/home/data/datasources/home_remote_datasource.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/domain/repositories/home_repository.dart';

final class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._dataSource);

  final HomeRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, HomeContent>> getHome({
    required String languageCode,
  }) async {
    try {
      final model = await _dataSource.getHome(languageCode: languageCode);
      return Right(model.toEntity());
    } on AppException catch (exception) {
      return Left(exception.toFailure());
    } on FormatException catch (exception) {
      return Left(ServerFailure(exception.message));
    } catch (exception) {
      return Left(ServerFailure(exception.toString()));
    }
  }
}
