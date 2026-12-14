import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/features/admin/domain/usecases/admin_order_usecases.dart';
import 'package:hetta/features/admin/domain/usecases/admin_orders_usecases.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';

/// ViewModel for one order's page in the dashboard: reads its file, and
/// steps in (moves it to another status or cancels it with a reason).
final class AdminOrderCubit extends LoadCubit<OrderFile> {
  AdminOrderCubit(
    this._file,
    this._setStatus,
    this._cancel, {
    required this.orderId,
  });

  final GetOrderFileUseCase _file;
  final SetOrderStatusUseCase _setStatus;
  final CancelOrderUseCase _cancel;
  final String orderId;

  @override
  Future<Either<Failure, OrderFile>> request() => _file(orderId);

  /// Returns the failure, if any, for the view.
  Future<Failure?> setStatus(OrderStatus status) =>
      _thenReload(_setStatus(orderId, status));

  /// Both sides are told why. Returns the failure, if any.
  Future<Failure?> cancel(String reason) =>
      _thenReload(_cancel(orderId, reason));

  Future<Failure?> _thenReload(Future<Either<Failure, Unit>> action) async {
    final Either<Failure, Unit> result = await action;
    if (isClosed) return null;
    if (result.isRight()) await load(silent: true);
    return result.getLeft().toNullable();
  }
}
