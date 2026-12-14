/// How search results are ordered.
enum SearchSort {
  /// Best match first: the name starts with the query, then contains it,
  /// then the closest spelling.
  relevance('relevance'),
  priceLowToHigh('price_asc'),
  priceHighToLow('price_desc');

  const SearchSort(this.wire);

  /// The value the server's search_products expects.
  final String wire;
}
