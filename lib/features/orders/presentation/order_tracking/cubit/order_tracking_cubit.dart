import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/orders/domain/usecases/get_order_tracking_usecase.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_state.dart';

/// ViewModel for the order tracking screen.
final class OrderTrackingCubit extends Cubit<OrderTrackingState> {
  OrderTrackingCubit(this._getOrderTracking)
    : super(const OrderTrackingLoading());

  final GetOrderTrackingUseCase _getOrderTracking;

  /// Loads the tracking for [orderId]. With [silent] set, the current content
  /// stays on screen while it refreshes (pull to refresh).
  Future<void> load({
    required String orderId,
    required String languageCode,
    bool silent = false,
  }) async {
    if (!silent || state is! OrderTrackingLoaded) {
      emit(const OrderTrackingLoading());
    }
    final result = await _getOrderTracking(
      orderId: orderId,
      languageCode: languageCode,
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(OrderTrackingError(failure)),
      (tracking) => emit(OrderTrackingLoaded(tracking)),
    );
  }
}
