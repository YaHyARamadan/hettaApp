import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/usecases/admin_orders_usecases.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

/// ViewModel for the admin's orders tab. New orders show up on their own:
/// the list is re-read every [refreshEvery].
final class AdminOrdersCubit extends LoadCubit<List<StaffOrder>> {
  AdminOrdersCubit(this._getOrders, this._setStatus) {
    _timer = Timer.periodic(refreshEvery, (_) => load(silent: true));
  }

  final GetAllOrdersUseCase _getOrders;
  final SetOrderStatusUseCase _setStatus;
  late final Timer _timer;

  static const Duration refreshEvery = Duration(seconds: 20);

  @override
  Future<Either<Failure, List<StaffOrder>>> request() => _getOrders();

  /// Moves an order to [status]; returns the failure, if any, for the view.
  Future<Failure?> setStatus(String orderId, OrderStatus status) async {
    final result = await _setStatus(orderId, status);
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
