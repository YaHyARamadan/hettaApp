import 'dart:math';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/domain/repositories/home_repository.dart';
import 'package:hetta/shared/domain/entities/offer.dart';

/// Loads the home page. Banners come highest priority first (paid ones);
/// banners with the same priority are shuffled, so each refresh shows a
/// different one first.
class GetHomeUseCase {
  GetHomeUseCase(this._repository, {Random? random})
    : _random = random ?? Random();

  final HomeRepository _repository;
  final Random _random;

  Future<Either<Failure, HomeContent>> call({
    required String languageCode,
  }) async {
    final result = await _repository.getHome(languageCode: languageCode);
    return result.map((content) => content.withOffers(order(content.offers)));
  }

  List<Offer> order(List<Offer> offers) {
    final Map<int, List<Offer>> byPriority = {};
    for (final Offer offer in offers) {
      byPriority.putIfAbsent(offer.priority, () => []).add(offer);
    }
    final List<int> priorities = byPriority.keys.toList()
      ..sort((a, b) => b.compareTo(a));
    return [
      for (final int priority in priorities)
        ...(byPriority[priority]!..shuffle(_random)),
    ];
  }
}
