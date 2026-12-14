import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:hetta/features/checkout/domain/entities/place_order_request.dart';

abstract interface class CheckoutRepository {
  /// Places the order and returns its id.
  Future<Either<Failure, String>> placeOrder(PlaceOrderRequest request);

  /// The delivery fee the server will charge, or null when it cannot say.
  Future<Either<Failure, DeliveryQuote?>> quoteDelivery(
    DeliveryQuoteRequest request,
  );
}
