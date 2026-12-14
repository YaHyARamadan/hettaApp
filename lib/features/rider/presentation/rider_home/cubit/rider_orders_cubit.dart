import 'dart:async';
import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/addresses/domain/usecases/location_usecases.dart';
import 'package:hetta/features/rider/domain/entities/rider_board.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

/// ViewModel for the rider: the orders they can take, the ones they asked
/// a price for and their own, re-read every [refreshEvery] so new orders
/// appear without pulling. While there is work it also reads where the
/// rider is (for the distance to each pickup) and, while they carry an
/// order, shares it with the customer's map.
final class RiderOrdersCubit extends LoadCubit<RiderBoard> {
  RiderOrdersCubit(
    this._getOrders,
    this._claim,
    this._markStep,
    this._reject, [
    this._currentPoint,
    this._shareLocation,
    this._offerPrice,
    this._withdrawPrice,
    this._rateCustomer,
    this._setPurchase,
  ]) {
    _timer = Timer.periodic(refreshEvery, (_) => load(silent: true));
  }

  final GetRiderOrdersUseCase _getOrders;
  final ClaimOrderUseCase _claim;
  final MarkRiderStepUseCase _markStep;
  final RejectOrderUseCase _reject;
  final GetCurrentPointUseCase? _currentPoint;
  final ShareRiderLocationUseCase? _shareLocation;
  final OfferPriceUseCase? _offerPrice;
  final WithdrawPriceUseCase? _withdrawPrice;
  final RateCustomerUseCase? _rateCustomer;
  final SetPurchaseUseCase? _setPurchase;
  late final Timer _timer;

  static const Duration refreshEvery = Duration(seconds: 15);

  @override
  Future<Either<Failure, RiderBoard>> request() async {
    final result = await _getOrders();
    final List<StaffOrder>? orders = result.toNullable();
    if (orders == null) return result.map((_) => const RiderBoard());
    final RiderBoard board = RiderBoard(orders: orders);
    if (board.available.isEmpty && board.active.isEmpty) return Right(board);
    final GeoPoint? here = await _here();
    if (here != null && board.active.isNotEmpty) {
      unawaited(_shareLocation?.call(here));
    }
    return Right(RiderBoard(orders: orders, here: here));
  }

  /// Where the rider is, or null without a permission or a fix (it tries
  /// again on the next refresh).
  Future<GeoPoint?> _here() async {
    final GetCurrentPointUseCase? currentPoint = _currentPoint;
    if (currentPoint == null) return null;
    final point = await currentPoint();
    return point.toNullable();
  }

  Future<Failure?> claim(String orderId) => _act(_claim(orderId));

  Future<Failure?> reject(String orderId) => _act(_reject(orderId));

  /// Marks the order's next step: at the restaurant, picked up, at the
  /// door, delivered. Picking up and delivering need [photo].
  Future<Failure?> advance(StaffOrder order, {Uint8List? photo}) =>
      _act(_markStep(order, photo: photo));

  /// Takes [order] for its price plus [extraInPiasters], if the customer
  /// accepts.
  Future<Failure?> offerPrice(StaffOrder order, int extraInPiasters) async {
    final OfferPriceUseCase? offer = _offerPrice;
    if (offer == null) return null;
    return _act(offer(order, extraInPiasters));
  }

  Future<Failure?> withdrawPrice(StaffOrder order) async {
    final WithdrawPriceUseCase? withdraw = _withdrawPrice;
    if (withdraw == null) return null;
    return _act(withdraw(order));
  }

  Future<Failure?> rateCustomer(StaffOrder order, int stars) async {
    final RateCustomerUseCase? rate = _rateCustomer;
    if (rate == null) return null;
    final result = await rate(order, stars);
    return result.getLeft().toNullable();
  }

  /// Records what a private order cost, with the receipt's photo.
  Future<Failure?> setPurchase(
    StaffOrder order,
    int amountInPiasters,
    Uint8List? receipt,
  ) async {
    final SetPurchaseUseCase? set = _setPurchase;
    if (set == null) return null;
    return _act(set(order, amountInPiasters, receipt));
  }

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
