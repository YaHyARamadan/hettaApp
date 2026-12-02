import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:hetta/features/favorites/domain/usecases/favorites_usecases.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_state.dart';

const Product _burger = Product(
  id: 'burger',
  name: 'Burger',
  priceInPiasters: 12000,
  imageUrl: '',
);
const Product _cola = Product(
  id: 'cola',
  name: 'Cola',
  priceInPiasters: 1500,
  imageUrl: '',
);

final class _FakeFavorites implements FavoritesRepository {
  _FakeFavorites({
    this.initial = const Right([_burger]),
    this.writeFails = false,
  });

  final Either<Failure, List<Product>> initial;
  final bool writeFails;
  final List<String> added = [];
  final List<String> removed = [];

  @override
  Future<Either<Failure, List<Product>>> getFavorites({
    required String languageCode,
  }) async => initial;

  @override
  Future<Either<Failure, Unit>> addFavorite(String productId) async {
    if (writeFails) return const Left(NetworkFailure('offline'));
    added.add(productId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> removeFavorite(String productId) async {
    if (writeFails) return const Left(NetworkFailure('offline'));
    removed.add(productId);
    return const Right(unit);
  }
}

FavoritesCubit _cubit(_FakeFavorites repository) => FavoritesCubit(
  GetFavoritesUseCase(repository),
  AddFavoriteUseCase(repository),
  RemoveFavoriteUseCase(repository),
);

void main() {
  test('load shows the favorites', () async {
    final cubit = _cubit(_FakeFavorites());
    addTearDown(cubit.close);

    await cubit.load('en');

    expect(cubit.state.status, FavoritesStatus.loaded);
    expect(cubit.state.isFavorite('burger'), isTrue);
    expect(cubit.state.isFavorite('cola'), isFalse);
  });

  test('ensureLoaded loads once', () async {
    final cubit = _cubit(_FakeFavorites());
    addTearDown(cubit.close);

    await cubit.ensureLoaded('en');
    cubit.state.products; // loaded
    await cubit.toggle(_cola);
    await cubit.ensureLoaded('en');

    // The second call didn't reload and drop the toggled item.
    expect(cubit.state.isFavorite('cola'), isTrue);
  });

  test('toggling an unsaved product adds it first in the list', () async {
    final repository = _FakeFavorites();
    final cubit = _cubit(repository);
    addTearDown(cubit.close);
    await cubit.load('en');

    await cubit.toggle(_cola);

    expect(repository.added, ['cola']);
    expect(cubit.state.products.map((p) => p.id), ['cola', 'burger']);
  });

  test('toggling a saved product removes it', () async {
    final repository = _FakeFavorites();
    final cubit = _cubit(repository);
    addTearDown(cubit.close);
    await cubit.load('en');

    await cubit.toggle(_burger);

    expect(repository.removed, ['burger']);
    expect(cubit.state.products, isEmpty);
  });

  test('a failed write puts the heart back and reports it', () async {
    final cubit = _cubit(_FakeFavorites(writeFails: true));
    addTearDown(cubit.close);
    await cubit.load('en');

    await cubit.toggle(_cola);

    expect(cubit.state.isFavorite('cola'), isFalse);
    expect(cubit.state.toggleFailure, const NetworkFailure('offline'));
  });

  test('a failed load reports the error', () async {
    final cubit = _cubit(
      _FakeFavorites(initial: const Left(NetworkFailure('offline'))),
    );
    addTearDown(cubit.close);

    await cubit.load('en');

    expect(cubit.state.status, FavoritesStatus.error);
  });
}
