import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/checkout/data/datasources/checkout_remote_datasource.dart';
import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:hetta/features/checkout/domain/entities/place_order_request.dart';
import 'package:hetta/features/checkout/domain/repositories/checkout_repository.dart';

final class CheckoutRepositoryImpl implements CheckoutRepository {
  const CheckoutRepositoryImpl(this._dataSource);

  final CheckoutRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, String>> placeOrder(PlaceOrderRequest request) =>
      guardRequest(() => _dataSource.placeOrder(request));

  @override
  Future<Either<Failure, DeliveryQuote?>> quoteDelivery(
    DeliveryQuoteRequest request,
  ) => guardRequest(() => _dataSource.quoteDelivery(request));
}
