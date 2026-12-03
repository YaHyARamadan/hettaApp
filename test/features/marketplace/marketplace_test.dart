import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/domain/entities/promo_code.dart';
import 'package:hetta/features/admin/domain/repositories/admin_repository.dart';
import 'package:hetta/features/admin/domain/usecases/admin_catalog_usecases.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/cart/domain/entities/cart_summary.dart';
import 'package:hetta/features/cart/domain/entities/pricing.dart';
import 'package:hetta/features/cart/domain/entities/promo.dart';
import 'package:hetta/features/requests/domain/repositories/requests_repository.dart';
import 'package:hetta/features/requests/domain/usecases/requests_usecases.dart';
import 'package:hetta/shared/domain/entities/product.dart';

final class _Admin implements AdminRepository {
  final List<String> saved = [];

  @override
  Future<Either<Failure, Unit>> savePromo(PromoCode promo) async {
    saved.add(promo.code);
    return const Right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Requests implements RequestsRepository {
  final List<String> made = [];

  @override
  Future<Either<Failure, Unit>> offer({
    required String requestId,
    required int itemsInPiasters,
    required int deliveryInPiasters,
    String note = '',
  }) async {
    made.add('$requestId:$itemsInPiasters+$deliveryInPiasters');
    return const Right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const Pricing _pricing = Pricing(
  deliveryFeeInPiasters: 2000,
  freeDeliveryFromInPiasters: 100000,
  etaMinutes: 30,
  isMember: false,
);

List<CartItem> _cart() => [
  const CartItem(
    product: Product(id: 'p', name: 'P', priceInPiasters: 10000, imageUrl: ''),
    quantity: 1,
  ),
];

void main() {
  test('an items promo takes a percent off the subtotal', () {
    final CartSummary summary = CartSummary.of(
      _cart(),
      pricing: _pricing,
      promo: const Promo(percent: 10),
    );
    expect(summary.discountInPiasters, 1000);
    expect(summary.totalInPiasters, 10000 + 2000 - 1000);
  });

  test('a delivery promo takes a percent off the delivery fee only', () {
    final CartSummary summary = CartSummary.of(
      _cart(),
      pricing: _pricing,
      promo: const Promo(percent: 50, onDelivery: true),
    );
    expect(summary.discountInPiasters, 1000);
    expect(summary.totalInPiasters, 10000 + 2000 - 1000);
  });

  test('promo codes are 3-20 letters or digits with 1-100 percent', () async {
    final repo = _Admin();
    final save = SavePromoUseCase(repo);

    expect((await save(const PromoCode(code: 'x'))).isLeft(), isTrue);
    expect(
      (await save(const PromoCode(code: 'HETTA20', percentOff: 0))).isLeft(),
      isTrue,
    );
    await save(const PromoCode(code: 'HETTA20', percentOff: 20));

    expect(repo.saved, ['HETTA20']);
  });

  test('a rider price needs a delivery fee', () async {
    final repo = _Requests();
    final offer = MakeOfferUseCase(repo);

    final bad = await offer(
      requestId: '1',
      itemsInPiasters: 5000,
      deliveryInPiasters: 0,
    );
    await offer(
      requestId: '1',
      itemsInPiasters: 5000,
      deliveryInPiasters: 1500,
    );

    expect(bad.getLeft().toNullable(), isA<ValidationFailure>());
    expect(repo.made, ['1:5000+1500']);
  });
}
