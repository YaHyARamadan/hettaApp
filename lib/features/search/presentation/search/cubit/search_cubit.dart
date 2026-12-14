import 'package:hetta/features/search/domain/entities/search_sort.dart';

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/search/domain/usecases/get_popular_searches_usecase.dart';
import 'package:hetta/features/search/domain/usecases/recent_searches_usecase.dart';
import 'package:hetta/features/search/domain/usecases/search_products_usecase.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_state.dart';

/// ViewModel for the search screen. Typing is debounced, and only the
/// response to the latest query is shown.
final class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._getPopularSearches, this._searchProducts, this._recent)
    : super(const SearchState());

  static const Duration _debounce = Duration(milliseconds: 300);

  final GetPopularSearchesUseCase _getPopularSearches;
  final SearchProductsUseCase _searchProducts;
  final RecentSearchesUseCase _recent;

  String _languageCode = 'ar';
  Timer? _debounceTimer;
  int _latestRequest = 0;

  Future<void> start(String languageCode) async {
    _languageCode = languageCode;
    emit(state.copyWith(recentSearches: _recent.get()));
    await Future.wait([_loadPopular(), _search(state.query)]);
  }

  /// Called on every keystroke.
  void onQueryChanged(String query) {
    emit(state.copyWith(query: query));
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, () => _search(query));
  }

  /// Called when the user submits the field or taps a suggestion chip.
  Future<void> submit(String query) async {
    _debounceTimer?.cancel();
    final String trimmed = query.trim();
    emit(state.copyWith(query: trimmed));
    if (trimmed.isNotEmpty) {
      final List<String> recent = await _recent.save(trimmed);
      if (isClosed) return;
      emit(state.copyWith(recentSearches: recent));
    }
    await _search(trimmed);
  }

  Future<void> clearRecentSearches() async {
    await _recent.clear();
    if (isClosed) return;
    emit(state.copyWith(recentSearches: const []));
  }

  Future<void> retry() => _search(state.query);

  /// Orders the results by [sort] and searches again.
  Future<void> setSort(SearchSort sort) {
    if (sort == state.sort) return Future.value();
    emit(state.copyWith(sort: sort));
    return _search(state.query);
  }

  Future<void> _loadPopular() async {
    final result = await _getPopularSearches(languageCode: _languageCode);
    if (isClosed) return;
    // Popular searches are a nice-to-have: on failure the section stays
    // hidden instead of blocking the screen.
    result.fold((_) {}, (popular) {
      emit(state.copyWith(popularSearches: popular));
    });
  }

  Future<void> _search(String query) async {
    final int request = ++_latestRequest;
    emit(state.copyWith(resultsStatus: SearchResultsStatus.loading));
    final result = await _searchProducts(
      query: query,
      languageCode: _languageCode,
      sort: state.sort,
    );
    if (isClosed || request != _latestRequest) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          resultsStatus: SearchResultsStatus.error,
          failure: failure,
        ),
      ),
      (products) => emit(
        state.copyWith(
          resultsStatus: SearchResultsStatus.loaded,
          results: products,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
