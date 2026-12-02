import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/catalog/domain/entities/category.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/offers/domain/entities/offer.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/home/domain/repositories/home_repository.dart';
import 'package:hetta/features/home/domain/usecases/get_home_usecase.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_cubit.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_state.dart';

final class _FakeHomeRepository implements HomeRepository {
  _FakeHomeRepository(this.responses);

  final List<Either<Failure, HomeContent>> responses;

  @override
  Future<Either<Failure, HomeContent>> getHome({
    required String languageCode,
  }) async => responses.removeAt(0);
}

const HomeContent _content = HomeContent(
  deliveryCity: 'Alexandria',
  hasUnreadNotifications: true,
  categories: [Category(id: 'food', name: 'Food', imageUrl: '')],
  offers: [
    Offer(
      id: 'offer',
      title: 'Special Offers',
      subtitle: "Don't miss out!",
      imageUrl: '',
    ),
  ],
  popularProducts: [
    Product(id: 'cola', name: 'Coca Cola', priceInPiasters: 2000, imageUrl: ''),
  ],
);

void main() {
  test('loads and emits content', () async {
    final HomeCubit cubit = HomeCubit(
      GetHomeUseCase(_FakeHomeRepository([const Right(_content)])),
    );
    addTearDown(cubit.close);

    await cubit.loadHome('en');

    expect(cubit.state, const HomeLoaded(_content));
  });

  test('emits an error when loading fails', () async {
    const ServerFailure failure = ServerFailure('failed');
    final HomeCubit cubit = HomeCubit(
      GetHomeUseCase(_FakeHomeRepository([const Left(failure)])),
    );
    addTearDown(cubit.close);

    await cubit.loadHome('en');

    expect(cubit.state, const HomeError(failure));
  });

  test('keeps content when refresh fails', () async {
    const NetworkFailure failure = NetworkFailure('offline');
    final HomeCubit cubit = HomeCubit(
      GetHomeUseCase(
        _FakeHomeRepository([const Right(_content), const Left(failure)]),
      ),
    );
    addTearDown(cubit.close);

    await cubit.loadHome('en');
    await cubit.refresh('en');

    expect(cubit.state, const HomeLoaded(_content, refreshFailure: failure));
  });
}
