import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/checkout/domain/entities/place_order_request.dart';

abstract interface class CheckoutRepository {
  /// Places the order and returns its id.
  Future<Either<Failure, String>> placeOrder(PlaceOrderRequest request);
}
