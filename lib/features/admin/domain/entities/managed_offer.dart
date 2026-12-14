import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/offer.dart';

/// A home banner offer as the admin edits it. An empty [id] is a new one.
final class ManagedOffer extends Equatable {
  const ManagedOffer({
    this.id = '',
    this.titleEn = '',
    this.titleAr = '',
    this.subtitleEn = '',
    this.subtitleAr = '',
    this.imageUrl = '',
    this.active = true,
    this.storeId,
    this.featured = false,
    this.theme = OfferTheme.yellow,
    this.priority = 0,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String subtitleEn;
  final String subtitleAr;
  final String imageUrl;
  final bool active;
  final String? storeId;

  /// A big full-width banner on the offers page.
  final bool featured;
  final OfferTheme theme;

  /// Paid placement on the home page, 0 to 100: higher shows first.
  final int priority;

  bool get isNew => id.isEmpty;

  @override
  List<Object?> get props => [
    id,
    titleEn,
    titleAr,
    subtitleEn,
    subtitleAr,
    imageUrl,
    active,
    storeId,
    featured,
    theme,
    priority,
  ];
}
