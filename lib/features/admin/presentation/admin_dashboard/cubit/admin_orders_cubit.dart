import 'dart:async';

import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_service.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

final class AdminOrdersCubit extends LoadCubit<List<StaffOrder>> {
  AdminOrdersCubit() {
    _timer = Timer.periodic(refreshEvery, (_) => load(silent: true));
  }

  final AdminService _service = AdminService();
  late final Timer _timer;

  static const Duration refreshEvery = Duration(seconds: 20);

  @override
  Future<List<StaffOrder>> request() => _service.getOrders();

  Future<Failure?> setStatus(String orderId, OrderStatus status) async {
    try {
      await _service.setOrderStatus(orderId, status);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      if (!isClosed) await load(silent: true);
      return toFailure(error);
    }
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
