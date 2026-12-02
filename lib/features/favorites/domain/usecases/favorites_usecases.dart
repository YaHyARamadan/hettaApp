import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/favorites/domain/repositories/favorites_repository.dart';

class GetFavoritesUseCase {
  const GetFavoritesUseCase(this._repository);

  final FavoritesRepository _repository;

  Future<Either<Failure, List<Product>>> call({required String languageCode}) =>
      _repository.getFavorites(languageCode: languageCode);
}

class AddFavoriteUseCase {
  const AddFavoriteUseCase(this._repository);

  final FavoritesRepository _repository;

  Future<Either<Failure, Unit>> call(String productId) =>
      _repository.addFavorite(productId);
}

class RemoveFavoriteUseCase {
  const RemoveFavoriteUseCase(this._repository);

  final FavoritesRepository _repository;

  Future<Either<Failure, Unit>> call(String productId) =>
      _repository.removeFavorite(productId);
}
