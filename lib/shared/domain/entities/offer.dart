import 'package:equatable/equatable.dart';

/// The color style an offer's owner picks for its banner.
enum OfferTheme {
  yellow,
  cream,
  dark,
  red,
  green;

  static OfferTheme parse(Object? value) =>
      OfferTheme.values.asNameMap()['$value'] ?? OfferTheme.yellow;
}

/// An offer, from Hetta itself or from one restaurant ([storeId]).
final class Offer extends Equatable {
  const Offer({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.featured = false,
    this.theme = OfferTheme.yellow,
    this.storeId,
    this.priority = 0,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;

  /// A big full-width banner at the top of the offers page.
  final bool featured;
  final OfferTheme theme;

  /// The restaurant running the offer; null for Hetta-wide offers.
  final String? storeId;

  /// Paid placement, 0 to 100: a higher one shows first on the home page.
  final int priority;

  @override
  List<Object?> get props => [
    id,
    title,
    subtitle,
    imageUrl,
    featured,
    theme,
    storeId,
    priority,
  ];
}
