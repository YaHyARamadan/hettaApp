import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:hetta/features/checkout/domain/repositories/checkout_repository.dart';

/// Asks the server what delivery will cost; null when the server cannot
/// quote yet (an older database), so checkout keeps the cart's estimate.
class GetDeliveryQuoteUseCase {
  const GetDeliveryQuoteUseCase(this._repository);

  final CheckoutRepository _repository;

  Future<Either<Failure, DeliveryQuote?>> call(DeliveryQuoteRequest request) =>
      _repository.quoteDelivery(request);
}
