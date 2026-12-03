import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

/// ViewModel for the rider: open orders and their own, re-read every
/// [refreshEvery] so new orders appear without pulling.
final class RiderOrdersCubit extends LoadCubit<List<StaffOrder>> {
  RiderOrdersCubit(this._getOrders, this._claim, this._pickUp, this._deliver) {
    _timer = Timer.periodic(refreshEvery, (_) => load(silent: true));
  }

  final GetRiderOrdersUseCase _getOrders;
  final ClaimOrderUseCase _claim;
  final PickUpOrderUseCase _pickUp;
  final DeliverOrderUseCase _deliver;
  late final Timer _timer;

  static const Duration refreshEvery = Duration(seconds: 15);

  @override
  Future<Either<Failure, List<StaffOrder>>> request() => _getOrders();

  Future<Failure?> claim(String orderId) => _act(_claim(orderId));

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
