import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/checkout/domain/entities/place_order_request.dart';
import 'package:hetta/features/checkout/domain/repositories/checkout_repository.dart';

class PlaceOrderUseCase {
  const PlaceOrderUseCase(this._repository);

  final CheckoutRepository _repository;

  Future<Either<Failure, String>> call(PlaceOrderRequest request) =>
      _repository.placeOrder(request);
}
