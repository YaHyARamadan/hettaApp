import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/domain/entities/order_status.dart';
import 'package:hetta/features/orders/domain/entities/order_summary.dart';

enum OrdersFilter { all, pending, onTheWay, delivered }

enum OrdersLoadStatus { loading, loaded, error }

final class OrdersState extends Equatable {
  const OrdersState({
    this.status = OrdersLoadStatus.loading,
    this.orders = const [],
    this.filter = OrdersFilter.all,
    this.failure,
  });

  final OrdersLoadStatus status;
  final List<OrderSummary> orders;
  final OrdersFilter filter;
  final Failure? failure;

  /// The orders the selected filter lets through. Cancelled orders only show
  /// under "all".
  List<OrderSummary> get filtered => [
    for (final OrderSummary order in orders)
      if (_matches(order.status)) order,
  ];

  bool _matches(OrderStatus status) => switch (filter) {
    OrdersFilter.all => true,
    OrdersFilter.pending =>
      status == OrderStatus.pending || status == OrderStatus.preparing,
    OrdersFilter.onTheWay => status == OrderStatus.onTheWay,
    OrdersFilter.delivered => status == OrderStatus.delivered,
  };

  OrdersState copyWith({
    OrdersLoadStatus? status,
    List<OrderSummary>? orders,
    OrdersFilter? filter,
    Failure? failure,
  }) => OrdersState(
    status: status ?? this.status,
    orders: orders ?? this.orders,
    filter: filter ?? this.filter,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, orders, filter, failure];
}
