import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/domain/repositories/home_repository.dart';
import 'package:hetta/features/home/domain/usecases/get_home_usecase.dart';
import 'package:hetta/shared/domain/entities/offer.dart';

final class _OneHome implements HomeRepository {
  const _OneHome(this.content);

  final HomeContent content;

  @override
  Future<Either<Failure, HomeContent>> getHome({
    required String languageCode,
  }) async => Right(content);
}

Offer _offer(String id, int priority) =>
    Offer(id: id, title: id, subtitle: '', imageUrl: '', priority: priority);

void main() {
  final List<Offer> offers = [
    _offer('free-a', 0),
    _offer('paid', 90),
    _offer('free-b', 0),
    _offer('boost-a', 10),
    _offer('boost-b', 10),
  ];

  test('paid banners come first, then by priority', () async {
    for (int seed = 0; seed < 20; seed++) {
      final GetHomeUseCase useCase = GetHomeUseCase(
        _OneHome(
          HomeContent(
            deliveryCity: '',
            hasUnreadNotifications: false,
            categories: const [],
            offers: offers,
            popularProducts: const [],
          ),
        ),
        random: Random(seed),
      );
      final HomeContent home = (await useCase(languageCode: 'en'))
          .getOrElse((_) => throw StateError('failed'));
      expect(home.offers.map((o) => o.priority), [90, 10, 10, 0, 0]);
    }
  });

  test('banners with the same priority change order between refreshes', () {
    final Set<String> firsts = {
      for (int seed = 0; seed < 30; seed++)
        GetHomeUseCase(
          const _OneHome(
            HomeContent(
              deliveryCity: '',
              hasUnreadNotifications: false,
              categories: [],
              offers: [],
              popularProducts: [],
            ),
          ),
          random: Random(seed),
        ).order(offers)[1].id,
    };
    expect(firsts, {'boost-a', 'boost-b'});
  });
}
