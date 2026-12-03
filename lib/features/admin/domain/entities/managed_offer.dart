import 'package:equatable/equatable.dart';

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
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String subtitleEn;
  final String subtitleAr;
  final String imageUrl;
  final bool active;
  final String? storeId;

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
  ];
}
