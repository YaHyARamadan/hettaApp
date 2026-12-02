import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/offers/domain/entities/offer.dart';

abstract interface class OffersRepository {
  /// The active offers, in display order.
  Future<Either<Failure, List<Offer>>> getOffers({
    required String languageCode,
  });
}
