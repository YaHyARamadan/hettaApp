import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/data/orders_service.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_state.dart';

/// ViewModel for the order tracking screen.
final class OrderTrackingCubit extends Cubit<OrderTrackingState> {
  OrderTrackingCubit() : super(const OrderTrackingLoading());

  final OrdersService _service = OrdersService();
  Timer? _refresh;

  static const Duration refreshEvery = Duration(seconds: 8);

  Future<void> load({
    required String orderId,
    required String languageCode,
    bool silent = false,
  }) async {
    if (!silent || state is! OrderTrackingLoaded) {
      emit(const OrderTrackingLoading());
    }
    try {
      final OrderTracking tracking = await _service.getOrderTracking(
        orderId: orderId,
        languageCode: languageCode,
      );
      if (isClosed) return;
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
    } catch (error) {
      if (isClosed) return;
      if (state is! OrderTrackingLoaded) {
        emit(OrderTrackingError(toFailure(error)));
      }
    }
  }

  @override
  Future<void> close() {
    _refresh?.cancel();
    return super.close();
  }

  Future<Failure?> respondToFee({
    required String orderId,
    required String languageCode,
    required bool accept,
    String? priceChangeId,
  }) async {
    Failure? failure;
    try {
      await _service.respondToExtraFee(
        orderId,
        accept: accept,
        priceChangeId: priceChangeId,
      );
    } catch (error) {
      failure = toFailure(error);
    }
    if (isClosed) return null;
    await load(orderId: orderId, languageCode: languageCode, silent: true);
    return failure;
  }
}
