import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/domain/entities/order_status.dart';
import 'package:hetta/features/orders/domain/entities/order_summary.dart';
import 'package:hetta/features/orders/data/datasources/orders_remote_datasource.dart';

/// Dev-only orders, kept in memory so a rating survives navigation.
final class OrdersMockDataSource implements OrdersRemoteDataSource {
  OrdersMockDataSource({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;
  final Map<String, int> _ratings = {};
  final Set<String> _cancelled = {};

  static final DateTime _base = DateTime(2026, 11, 2, 13, 45);

  static const List<OrderLine> _lines = [
    OrderLine(
      productId: 'classic-burger',
      name: 'Classic Burger',
      imageUrl: 'assets/images/products/burger.png',
      quantity: 1,
      unitPriceInPiasters: 12000,
    ),
    OrderLine(
      productId: 'margherita-pizza',
      name: 'Margherita Pizza',
      imageUrl: 'assets/images/products/pizza.png',
      quantity: 1,
      unitPriceInPiasters: 15000,
    ),
  ];

  static final Map<String, OrderDetails> _orders = {
    '12345': OrderDetails(
      id: '12345',
      status: OrderStatus.delivered,
      createdAt: _base,
      lines: _lines,
      subtotalInPiasters: 27000,
      deliveryFeeInPiasters: 2000,
      discountInPiasters: 0,
      totalInPiasters: 29000,
    ),
    '12344': OrderDetails(
      id: '12344',
      status: OrderStatus.onTheWay,
      createdAt: _base.subtract(const Duration(days: 1)),
      lines: _lines,
      subtotalInPiasters: 24250,
      deliveryFeeInPiasters: 0,
      discountInPiasters: 0,
      totalInPiasters: 24250,
    ),
    '12343': OrderDetails(
      id: '12343',
      status: OrderStatus.pending,
      createdAt: _base.subtract(const Duration(days: 3)),
      lines: _lines.take(1).toList(),
      subtotalInPiasters: 9800,
      deliveryFeeInPiasters: 0,
      discountInPiasters: 0,
      totalInPiasters: 9800,
    ),
    '12342': OrderDetails(
      id: '12342',
      status: OrderStatus.cancelled,
      createdAt: _base.subtract(const Duration(days: 5)),
      lines: _lines.take(1).toList(),
      subtotalInPiasters: 12000,
      deliveryFeeInPiasters: 0,
      discountInPiasters: 0,
      totalInPiasters: 12000,
    ),
  };

  @override
  Future<List<OrderSummary>> getOrders() async {
    await Future<void>.delayed(delay);
    return [
      for (final OrderDetails order in _orders.values)
        OrderSummary(
          id: order.id,
          status: order.status,
          createdAt: order.createdAt,
          totalInPiasters: order.totalInPiasters,
          itemCount: order.lines.fold(0, (int sum, l) => sum + l.quantity),
        ),
    ];
  }

  @override
  Future<OrderDetails> getOrderDetails(String orderId) async {
    await Future<void>.delayed(delay);
    final OrderDetails? order = _orders[orderId];
    if (order == null) {
      throw ServerException('Order $orderId not found.', code: 404);
    }
    final int? stars = _ratings[orderId];
    final OrderDetails rated = stars == null ? order : order.withRating(stars);
    return _cancelled.contains(orderId)
        ? rated.withStatus(OrderStatus.cancelled)
        : rated;
  }

  @override
  Future<int> clearHistory() async => 0;

  @override
  Future<void> cancelOrder(String orderId) async {
    _cancelled.add(orderId);
  }

  @override
  Future<void> rateOrder(String orderId, int stars) async {
    await Future<void>.delayed(delay);
    _ratings[orderId] = stars;
  }
}
