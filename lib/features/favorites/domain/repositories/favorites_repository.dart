import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';

abstract interface class FavoritesRepository {
  /// The signed-in user's favorite products, newest first.
  Future<Either<Failure, List<Product>>> getFavorites({
    required String languageCode,
  });

  Future<Either<Failure, Unit>> addFavorite(String productId);

  Future<Either<Failure, Unit>> removeFavorite(String productId);
}
