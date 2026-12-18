import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/search/data/search_service.dart';
import 'package:hetta/features/search/domain/entities/search_sort.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_state.dart';
import 'package:hetta/shared/domain/entities/product.dart';

/// ViewModel for the search screen. Typing is debounced, and only the
/// response to the latest query is shown.
final class SearchCubit extends Cubit<SearchState> {
  SearchCubit() : super(const SearchState());

  static const Duration _debounce = Duration(milliseconds: 300);

  final SearchService _service = SearchService();

  String _languageCode = 'ar';
  Timer? _debounceTimer;
  int _latestRequest = 0;

  Future<void> start(String languageCode) async {
    _languageCode = languageCode;
    emit(state.copyWith(recentSearches: _service.getRecentSearches()));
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
      final List<String> recent = await _service.saveRecentSearch(trimmed);
      if (isClosed) return;
      emit(state.copyWith(recentSearches: recent));
    }
    await _search(trimmed);
  }

  Future<void> clearRecentSearches() async {
    await _service.clearRecentSearches();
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
    try {
      final List<String> popular = await _service.getPopularSearches(
        languageCode: _languageCode,
      );
      if (isClosed) return;
      emit(state.copyWith(popularSearches: popular));
    } catch (_) {
      // Popular searches are a nice-to-have: on failure the section stays hidden.
    }
  }

  Future<void> _search(String query) async {
    final int request = ++_latestRequest;
    emit(state.copyWith(resultsStatus: SearchResultsStatus.loading));
    try {
      final List<Product> products = await _service.searchProducts(
        query: query,
        languageCode: _languageCode,
        sort: state.sort,
      );
      if (isClosed || request != _latestRequest) return;
      emit(
        state.copyWith(
          resultsStatus: SearchResultsStatus.loaded,
          results: products,
        ),
      );
    } catch (error) {
      if (isClosed || request != _latestRequest) return;
      emit(
        state.copyWith(
          resultsStatus: SearchResultsStatus.error,
          failure: toFailure(error),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
