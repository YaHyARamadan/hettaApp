import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/domain/usecases/get_order_tracking_usecase.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_state.dart';

/// ViewModel for the order tracking screen.
final class OrderTrackingCubit extends Cubit<OrderTrackingState> {
  OrderTrackingCubit(this._getOrderTracking, [this._respondToFee])
    : super(const OrderTrackingLoading());

  final GetOrderTrackingUseCase _getOrderTracking;
  final RespondToExtraFeeUseCase? _respondToFee;
  Timer? _refresh;

  /// How often an order that is still in progress is re-read, so the screen
  /// follows the shop moving it along.
  static const Duration refreshEvery = Duration(seconds: 8);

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
      (failure) {
        if (state is! OrderTrackingLoaded) emit(OrderTrackingError(failure));
      },
      (tracking) {
        emit(OrderTrackingLoaded(tracking));
        _refresh?.cancel();
        if (tracking.status.isActive) {
          _refresh = Timer(
            refreshEvery,
            () => load(
              orderId: orderId,
              languageCode: languageCode,
              silent: true,
            ),
          );
        }
      },
    );
  }

  @override
  Future<void> close() {
    _refresh?.cancel();
    return super.close();
  }

  /// The customer's answer to the rider's extra fee; reloads the order.
  Future<Failure?> respondToFee({
    required String orderId,
    required String languageCode,
    required bool accept,
    String? priceChangeId,
  }) async {
    final RespondToExtraFeeUseCase? respond = _respondToFee;
    if (respond == null) return null;
    final result = await respond(
      orderId,
      accept: accept,
      priceChangeId: priceChangeId,
    );
    if (isClosed) return null;
    await load(orderId: orderId, languageCode: languageCode, silent: true);
    return result.getLeft().toNullable();
  }
}
