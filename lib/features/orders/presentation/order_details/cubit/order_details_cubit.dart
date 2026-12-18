import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/data/orders_service.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_state.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';

/// ViewModel for an order's page: its details, rating and reorder.
final class OrderDetailsCubit extends Cubit<OrderDetailsState> {
  OrderDetailsCubit() : super(const OrderDetailsLoading());

  final OrdersService _service = OrdersService();

  Future<void> load(String orderId, {bool silent = false}) async {
    if (!silent || state is! OrderDetailsLoaded) {
      emit(const OrderDetailsLoading());
    }
    try {
      final OrderDetails details = await _service.getOrderDetails(orderId);
      if (isClosed) return;
      emit(OrderDetailsLoaded(details));
    } catch (error) {
      if (isClosed) return;
      if (state is! OrderDetailsLoaded) {
        emit(OrderDetailsError(toFailure(error)));
      }
    }
  }

  Future<void> rate(int stars) async {
    final OrderDetailsState current = state;
    if (current is! OrderDetailsLoaded || current.isBusy) return;
    emit(OrderDetailsLoaded(current.details, isBusy: true));
    try {
      await _service.rateOrder(current.details.id, stars);
      if (isClosed) return;
      emit(OrderDetailsLoaded(current.details.withRating(stars)));
    } catch (error) {
      if (isClosed) return;
      emit(
        OrderDetailsLoaded(current.details, actionFailure: toFailure(error)),
      );
    }
  }

  Future<void> cancel() async {
    final OrderDetailsState current = state;
    if (current is! OrderDetailsLoaded || current.isBusy) return;
    emit(OrderDetailsLoaded(current.details, isBusy: true));
    try {
      await _service.cancelOrder(current.details.id);
      if (isClosed) return;
      emit(
        OrderDetailsLoaded(current.details.withStatus(OrderStatus.cancelled)),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        OrderDetailsLoaded(current.details, actionFailure: toFailure(error)),
      );
    }
  }

  Future<void> reorder(String languageCode) async {
    final OrderDetailsState current = state;
    if (current is! OrderDetailsLoaded || current.isBusy) return;
    emit(OrderDetailsLoaded(current.details, isBusy: true));
    try {
      final List<ReorderLine> lines = await _service.reorder(
        current.details,
        languageCode: languageCode,
      );
      if (isClosed) return;
      emit(OrderDetailsLoaded(current.details, reorderLines: lines));
    } catch (error) {
      if (isClosed) return;
      emit(
        OrderDetailsLoaded(current.details, actionFailure: toFailure(error)),
      );
    }
  }
}
