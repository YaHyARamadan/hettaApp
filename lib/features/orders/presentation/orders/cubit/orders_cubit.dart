import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/orders/domain/usecases/orders_usecases.dart';
import 'package:hetta/features/orders/presentation/orders/cubit/orders_state.dart';

/// ViewModel for the orders tab: the user's orders and the status filter.
final class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._getOrders) : super(const OrdersState());

  final GetOrdersUseCase _getOrders;

  /// Loads the orders. With [silent] set, the current list stays on screen
  /// while it reloads (pull to refresh).
  Future<void> load({bool silent = false}) async {
    if (!silent || state.status != OrdersLoadStatus.loaded) {
      emit(state.copyWith(status: OrdersLoadStatus.loading));
    }
    final result = await _getOrders();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(status: OrdersLoadStatus.error, failure: failure),
      ),
      (orders) =>
          emit(state.copyWith(status: OrdersLoadStatus.loaded, orders: orders)),
    );
  }

  void selectFilter(OrdersFilter filter) =>
      emit(state.copyWith(filter: filter));
}
