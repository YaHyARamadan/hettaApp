import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/favorites/data/datasources/favorites_remote_datasource.dart';
import 'package:hetta/features/favorites/domain/repositories/favorites_repository.dart';

final class FavoritesRepositoryImpl implements FavoritesRepository {
  const FavoritesRepositoryImpl(this._dataSource);

  final FavoritesRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, List<Product>>> getFavorites({
    required String languageCode,
  }) => guardRequest(() async {
    final models = await _dataSource.getFavorites(languageCode: languageCode);
    return [for (final model in models) model.toEntity()];
  });

  @override
  Future<Either<Failure, Unit>> addFavorite(String productId) =>
      guardRequest(() async {
        await _dataSource.addFavorite(productId);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> removeFavorite(String productId) =>
      guardRequest(() async {
        await _dataSource.removeFavorite(productId);
        return unit;
      });
}
