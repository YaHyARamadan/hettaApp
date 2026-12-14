import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/features/orders/domain/usecases/orders_usecases.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_state.dart';

/// ViewModel for an order's page: its details, rating and reorder.
final class OrderDetailsCubit extends Cubit<OrderDetailsState> {
  OrderDetailsCubit(this._getDetails, this._rate, this._cancel, this._reorder)
    : super(const OrderDetailsLoading());

  final GetOrderDetailsUseCase _getDetails;
  final RateOrderUseCase _rate;
  final CancelOrderUseCase _cancel;
  final ReorderUseCase _reorder;

  /// Loads the order. With [silent] set, the page stays on screen while it
  /// is read again, and a failure keeps what was shown.
  Future<void> load(String orderId, {bool silent = false}) async {
    if (!silent || state is! OrderDetailsLoaded) {
      emit(const OrderDetailsLoading());
    }
    final result = await _getDetails(orderId);
    if (isClosed) return;
    result.fold((failure) {
      if (state is! OrderDetailsLoaded) emit(OrderDetailsError(failure));
    }, (details) => emit(OrderDetailsLoaded(details)));
  }

  Future<void> rate(int stars) async {
    final OrderDetailsState current = state;
    if (current is! OrderDetailsLoaded || current.isBusy) return;
    emit(OrderDetailsLoaded(current.details, isBusy: true));
    final result = await _rate(current.details.id, stars);
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(OrderDetailsLoaded(current.details, actionFailure: failure)),
      (_) => emit(OrderDetailsLoaded(current.details.withRating(stars))),
    );
  }

  Future<void> cancel() async {
    final OrderDetailsState current = state;
    if (current is! OrderDetailsLoaded || current.isBusy) return;
    emit(OrderDetailsLoaded(current.details, isBusy: true));
    final result = await _cancel(current.details.id);
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(OrderDetailsLoaded(current.details, actionFailure: failure)),
      (_) => emit(
        OrderDetailsLoaded(current.details.withStatus(OrderStatus.cancelled)),
      ),
    );
  }

  /// Prepares the order's products to go back into the cart.
  Future<void> reorder(String languageCode) async {
    final OrderDetailsState current = state;
    if (current is! OrderDetailsLoaded || current.isBusy) return;
    emit(OrderDetailsLoaded(current.details, isBusy: true));
    final result = await _reorder(current.details, languageCode: languageCode);
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(OrderDetailsLoaded(current.details, actionFailure: failure)),
      (lines) => emit(OrderDetailsLoaded(current.details, reorderLines: lines)),
    );
  }
}
