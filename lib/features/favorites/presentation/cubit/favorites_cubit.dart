import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/favorites/data/favorites_service.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:hetta/shared/domain/entities/product.dart';

/// The app-wide favorites ViewModel, shared by the heart on the product page
/// and the favorites screen. A heart tap shows at once and is undone if it
/// can't be saved.
final class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit() : super(const FavoritesState());

  final FavoritesService _service = FavoritesService();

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
    try {
      final List<Product> products = await _service.getFavorites(
        languageCode: languageCode,
      );
      if (isClosed) return;
      emit(state.copyWith(status: FavoritesStatus.loaded, products: products));
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: FavoritesStatus.error,
          failure: toFailure(error),
        ),
      );
    }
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
    try {
      if (wasFavorite) {
        await _service.removeFavorite(product.id);
      } else {
        await _service.addFavorite(product.id);
      }
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(products: before, toggleFailure: toFailure(error)));
    }
  }
}
