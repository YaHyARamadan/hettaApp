import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/data/orders_service.dart';
import 'package:hetta/features/orders/domain/entities/order_summary.dart';
import 'package:hetta/features/orders/presentation/orders/cubit/orders_state.dart';

/// ViewModel for the orders tab: the user's orders and the status filter.
final class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit() : super(const OrdersState());

  final OrdersService _service = OrdersService();

  Future<void> load({bool silent = false}) async {
    if (!silent || state.status != OrdersLoadStatus.loaded) {
      emit(state.copyWith(status: OrdersLoadStatus.loading));
    }
    try {
      final List<OrderSummary> orders = await _service.getOrders();
      if (isClosed) return;
      emit(state.copyWith(status: OrdersLoadStatus.loaded, orders: orders));
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: OrdersLoadStatus.error,
          failure: toFailure(error),
        ),
      );
    }
  }

  Future<void> clearHistory() async {
    try {
      await _service.clearHistory();
      if (isClosed) return;
      await load(silent: true);
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: OrdersLoadStatus.error,
          failure: toFailure(error),
        ),
      );
    }
  }

  void selectFilter(OrdersFilter filter) =>
      emit(state.copyWith(filter: filter));
}
