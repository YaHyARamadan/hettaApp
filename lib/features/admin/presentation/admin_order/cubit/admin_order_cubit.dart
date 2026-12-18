import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_order_service.dart';
import 'package:hetta/features/admin/data/admin_service.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';

final class AdminOrderCubit extends LoadCubit<OrderFile> {
  AdminOrderCubit(this.orderId);

  final AdminOrderService _orderService = AdminOrderService();
  final AdminService _adminService = AdminService();
  final String orderId;

  @override
  Future<OrderFile> request() => _orderService.file(orderId);

  Future<Failure?> setStatus(OrderStatus status) =>
      _thenReload(() => _adminService.setOrderStatus(orderId, status));

  Future<Failure?> cancel(String reason) =>
      _thenReload(() => _orderService.cancel(orderId, reason));

  Future<Failure?> _thenReload(Future<void> Function() action) async {
    try {
      await action();
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }
}
