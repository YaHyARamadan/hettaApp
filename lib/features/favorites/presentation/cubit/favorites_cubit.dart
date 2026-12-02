import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/favorites/domain/usecases/favorites_usecases.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_state.dart';

/// The app-wide favorites ViewModel, shared by the heart on the product page
/// and the favorites screen. A heart tap shows at once and is undone if it
/// can't be saved.
final class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._getFavorites, this._add, this._remove)
    : super(const FavoritesState());

  final GetFavoritesUseCase _getFavorites;
  final AddFavoriteUseCase _add;
  final RemoveFavoriteUseCase _remove;

  /// Loads the favorites the first time something needs to know them.
  Future<void> ensureLoaded(String languageCode) async {
    if (state.status == FavoritesStatus.initial) await load(languageCode);
  }

  /// Loads the favorites. With [silent] set, the current list stays on
  /// screen while it reloads.
  Future<void> load(String languageCode, {bool silent = false}) async {
    if (!silent || state.status != FavoritesStatus.loaded) {
      emit(state.copyWith(status: FavoritesStatus.loading));
    }
    final result = await _getFavorites(languageCode: languageCode);
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(state.copyWith(status: FavoritesStatus.error, failure: failure)),
      (products) => emit(
        state.copyWith(status: FavoritesStatus.loaded, products: products),
      ),
    );
  }

  Future<void> toggle(Product product) async {
    final bool wasFavorite = state.isFavorite(product.id);
    final List<Product> before = state.products;
    emit(
      state.copyWith(
        status: FavoritesStatus.loaded,
        products: wasFavorite
            ? [
                for (final p in before)
                  if (p.id != product.id) p,
              ]
            : [product, ...before],
      ),
    );
    final result = wasFavorite
        ? await _remove(product.id)
        : await _add(product.id);
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(state.copyWith(products: before, toggleFailure: failure)),
      (_) {},
    );
  }
}
