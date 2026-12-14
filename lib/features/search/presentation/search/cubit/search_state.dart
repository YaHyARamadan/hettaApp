import 'package:hetta/features/search/domain/entities/search_sort.dart';
import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/shared/domain/entities/product.dart';

enum SearchResultsStatus { loading, loaded, error }

final class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.recentSearches = const [],
    this.popularSearches = const [],
    this.resultsStatus = SearchResultsStatus.loading,
    this.results = const [],
    this.failure,
    this.sort = SearchSort.relevance,
  });

  final String query;
  final List<String> recentSearches;
  final List<String> popularSearches;
  final SearchResultsStatus resultsStatus;
  final List<Product> results;
  final Failure? failure;
  final SearchSort sort;

  SearchState copyWith({
    String? query,
    List<String>? recentSearches,
    List<String>? popularSearches,
    SearchResultsStatus? resultsStatus,
    List<Product>? results,
    Failure? failure,
    SearchSort? sort,
  }) => SearchState(
    query: query ?? this.query,
    recentSearches: recentSearches ?? this.recentSearches,
    popularSearches: popularSearches ?? this.popularSearches,
    resultsStatus: resultsStatus ?? this.resultsStatus,
    results: results ?? this.results,
    failure: failure,
    sort: sort ?? this.sort,
  );

  @override
  List<Object?> get props => [
    query,
    recentSearches,
    popularSearches,
    resultsStatus,
    results,
    failure,
    sort,
  ];
}
