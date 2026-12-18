import 'dart:async';
import 'dart:typed_data';

import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/addresses/data/addresses_service.dart';
import 'package:hetta/features/rider/data/rider_service.dart';
import 'package:hetta/features/rider/domain/entities/rider_board.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

/// ViewModel for the rider: the orders they can take and their own.
final class RiderOrdersCubit extends LoadCubit<RiderBoard> {
  RiderOrdersCubit() {
    _timer = Timer.periodic(refreshEvery, (_) => load(silent: true));
  }

  final RiderService _service = RiderService();
  final AddressesService _addresses = AddressesService();
  late final Timer _timer;

  static const Duration refreshEvery = Duration(seconds: 15);

  @override
  Future<RiderBoard> request() async {
    final List<StaffOrder> orders = await _service.getOrders();
    final RiderBoard board = RiderBoard(orders: orders);
    if (board.available.isEmpty && board.active.isEmpty) return board;
    final GeoPoint? here = await _here();
    if (here != null && board.active.isNotEmpty) {
      unawaited(_service.shareLocation(here).catchError((_) {}));
    }
    return RiderBoard(orders: orders, here: here);
  }

  Future<GeoPoint?> _here() async {
    try {
      return await _addresses.currentPoint();
    } catch (_) {
      return null;
    }
  }

  Future<Failure?> claim(String orderId) => _act(() => _service.claim(orderId));

  Future<Failure?> reject(String orderId) =>
      _act(() => _service.reject(orderId));

  Future<Failure?> advance(StaffOrder order, {Uint8List? photo}) =>
      _act(() => _service.markStep(order, photo: photo));

  Future<Failure?> offerPrice(StaffOrder order, int extraInPiasters) =>
      _act(() => _service.offerPrice(order, extraInPiasters));

  Future<Failure?> withdrawPrice(StaffOrder order) =>
      _act(() => _service.withdrawPrice(order));

  Future<Failure?> rateCustomer(StaffOrder order, int stars) async {
    try {
      await _service.rateCustomer(order, stars);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }

  Future<Failure?> setPurchase(
    StaffOrder order,
    int amountInPiasters,
    Uint8List? receipt,
  ) => _act(() => _service.setPurchase(order, amountInPiasters, receipt));

  Future<Failure?> _act(Future<void> Function() action) async {
    try {
      await action();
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
