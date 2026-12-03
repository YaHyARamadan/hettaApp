import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/addresses/domain/usecases/location_usecases.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

/// ViewModel for the rider: open orders and their own, re-read every
/// [refreshEvery] so new orders appear without pulling.
final class RiderOrdersCubit extends LoadCubit<List<StaffOrder>> {
  RiderOrdersCubit(
    this._getOrders,
    this._claim,
    this._pickUp,
    this._deliver,
    this._reject, [
    this._currentPoint,
    this._shareLocation,
  ]) {
    _timer = Timer.periodic(refreshEvery, (_) => load(silent: true));
  }

  final GetRiderOrdersUseCase _getOrders;
  final ClaimOrderUseCase _claim;
  final PickUpOrderUseCase _pickUp;
  final DeliverOrderUseCase _deliver;
  final RejectOrderUseCase _reject;
  final GetCurrentPointUseCase? _currentPoint;
  final ShareRiderLocationUseCase? _shareLocation;
  late final Timer _timer;

  static const Duration refreshEvery = Duration(seconds: 15);

  @override
  Future<Either<Failure, List<StaffOrder>>> request() async {
    final result = await _getOrders();
    final List<StaffOrder> orders = result.getOrElse((_) => const []);
    if (orders.any((o) => o.assignedToMe && o.status.isActive)) {
      unawaited(_reportLocation());
    }
    return result;
  }

  /// While carrying an order, the rider's position goes to the customer's
  /// map. A missing permission or fix is skipped quietly; it retries on the
  /// next refresh.
  Future<void> _reportLocation() async {
    final GetCurrentPointUseCase? currentPoint = _currentPoint;
    final ShareRiderLocationUseCase? share = _shareLocation;
    if (currentPoint == null || share == null) return;
    final point = await currentPoint();
    await point.fold((_) async {}, (p) async => share(p));
  }

  Future<Failure?> claim(String orderId, {int extraFeeInPiasters = 0}) =>
      _act(_claim(orderId, extraFeeInPiasters: extraFeeInPiasters));

  Future<Failure?> reject(String orderId) => _act(_reject(orderId));

  Future<Failure?> pickUp(String orderId) => _act(_pickUp(orderId));

  Future<Failure?> deliver(String orderId) => _act(_deliver(orderId));

  Future<Failure?> _act(Future<Either<Failure, Unit>> action) async {
    final result = await action;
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
