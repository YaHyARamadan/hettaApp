import 'package:hetta/features/search/domain/entities/search_sort.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/features/search/data/datasources/search_remote_datasource.dart';
import 'package:hetta/features/search/data/repositories/search_repository_impl.dart';
import 'package:hetta/features/search/domain/usecases/get_popular_searches_usecase.dart';
import 'package:hetta/features/search/domain/usecases/recent_searches_usecase.dart';
import 'package:hetta/features/search/domain/usecases/search_products_usecase.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_cubit.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_state.dart';
import 'package:hetta/features/search/presentation/search/search_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_localized.dart';

/// Answers immediately so tests don't wait on the mock's delays.
final class _InstantSearchDataSource implements SearchRemoteDataSource {
  const _InstantSearchDataSource();

  static const List<ProductModel> _products = [
    ProductModel(
      id: 'burger',
      name: 'Classic Burger',
      priceInPiasters: 12000,
      imageUrl: '',
    ),
    ProductModel(
      id: 'pizza',
      name: 'Margherita Pizza',
      priceInPiasters: 15000,
      imageUrl: '',
    ),
  ];

  @override
  Future<List<String>> getPopularSearches({
    required String languageCode,
  }) async => const ['Pizza', 'Drinks'];

  @override
  Future<List<ProductModel>> searchProducts({
    required String query,
    required String languageCode,
    SearchSort sort = SearchSort.relevance,
  }) async => [
    for (final ProductModel product in _products)
      if (product.name.toLowerCase().contains(query.toLowerCase())) product,
  ];
}

Future<SearchCubit> _buildCubit({List<String> recent = const []}) async {
  SharedPreferences.setMockInitialValues({'recent_searches': recent});
  final repository = SearchRepositoryImpl(
    const _InstantSearchDataSource(),
    LocalStorage(await SharedPreferences.getInstance()),
  );
  return SearchCubit(
    GetPopularSearchesUseCase(repository),
    SearchProductsUseCase(repository),
    RecentSearchesUseCase(repository),
  );
}

void main() {
  group('SearchCubit', () {
    test('start loads recent, popular and suggested products', () async {
      final cubit = await _buildCubit(recent: ['Milk']);
      addTearDown(cubit.close);

      await cubit.start('en');

      expect(cubit.state.recentSearches, ['Milk']);
      expect(cubit.state.popularSearches, ['Pizza', 'Drinks']);
      expect(cubit.state.resultsStatus, SearchResultsStatus.loaded);
      expect(cubit.state.results, hasLength(2));
    });

    test('submit filters results and moves the query to the top', () async {
      final cubit = await _buildCubit(recent: ['Milk', 'pizza']);
      addTearDown(cubit.close);
      await cubit.start('en');

      await cubit.submit(' Pizza ');

      expect(cubit.state.query, 'Pizza');
      expect(cubit.state.recentSearches, ['Pizza', 'Milk']);
      expect(cubit.state.results.single.id, 'pizza');
    });

    test('clearRecentSearches empties the list', () async {
      final cubit = await _buildCubit(recent: ['Milk']);
      addTearDown(cubit.close);
      await cubit.start('en');

      await cubit.clearRecentSearches();

      expect(cubit.state.recentSearches, isEmpty);
    });

    test('a query without matches loads an empty result', () async {
      final cubit = await _buildCubit();
      addTearDown(cubit.close);
      await cubit.start('en');

      await cubit.submit('sushi');

      expect(cubit.state.resultsStatus, SearchResultsStatus.loaded);
      expect(cubit.state.results, isEmpty);
    });
  });

  group('SearchScreen', () {
    testWidgets('shows suggestions and searches when a chip is tapped', (
      tester,
    ) async {
      final cubit = await tester.runAsync(() => _buildCubit(recent: ['Milk']));
      await pumpLocalized(tester, SearchScreen(cubit: cubit));

      expect(find.text('Recent Searches'), findsOneWidget);
      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('Popular Searches'), findsOneWidget);
      expect(find.text('Classic Burger'), findsOneWidget);
      expect(find.text('Margherita Pizza'), findsOneWidget);

      await tester.tap(find.text('Pizza'));
      await tester.pumpAndSettle();

      expect(find.text('Classic Burger'), findsNothing);
      expect(find.text('Margherita Pizza'), findsOneWidget);
    });

    testWidgets('shows the empty state for a query without results', (
      tester,
    ) async {
      final cubit = await tester.runAsync(() => _buildCubit());
      await pumpLocalized(tester, SearchScreen(cubit: cubit));

      await tester.enterText(find.byType(EditableText), 'sushi');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.textContaining('No results for "sushi"'), findsOneWidget);
    });
  });
}
