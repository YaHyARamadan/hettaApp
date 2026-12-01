import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/home/data/datasources/home_remote_datasource.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/domain/repositories/home_repository.dart';

final class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._dataSource);

  final HomeRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, HomeContent>> getHome({
    required String languageCode,
  }) => guardRequest(() async {
    final model = await _dataSource.getHome(languageCode: languageCode);
    return model.toEntity();
  });
}
