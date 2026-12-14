import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:hetta/features/checkout/domain/entities/place_order_request.dart';
import 'package:hetta/features/checkout/data/datasources/checkout_remote_datasource.dart';

/// Dev-only: accepts every order.
final class CheckoutMockDataSource implements CheckoutRemoteDataSource {
  const CheckoutMockDataSource();

  @override
  Future<String> placeOrder(PlaceOrderRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return '12345';
  }

  @override
  Future<DeliveryQuote?> quoteDelivery(DeliveryQuoteRequest request) async =>
      null;
}
