import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/rider/data/datasources/rider_remote_datasource.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/domain/entities/rider_rating.dart';
import 'package:hetta/features/rider/domain/entities/rider_stats.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/features/rider/domain/repositories/rider_repository.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

final class RiderRepositoryImpl implements RiderRepository {
  const RiderRepositoryImpl(this._source);

  final RiderRemoteDataSource _source;

  Future<Either<Failure, Unit>> _done(Future<void> Function() call) =>
      guardRequest(() async {
        await call();
        return unit;
      });

  @override
  Future<Either<Failure, List<StaffOrder>>> getOrders() =>
      guardRequest(_source.getOrders);

  @override
  Future<Either<Failure, Unit>> claim(
    String orderId, {
    int extraFeeInPiasters = 0,
  }) => _done(() => _source.claim(orderId, extraFeeInPiasters));

  @override
  Future<Either<Failure, Unit>> reject(String orderId) =>
      _done(() => _source.reject(orderId));

  @override
  Future<Either<Failure, Unit>> markStep(
    String orderId,
    RiderStep step, {
    Uint8List? photo,
  }) => _done(() => _source.markStep(orderId, step, photo: photo));

  @override
  Future<Either<Failure, Unit>> shareLocation(GeoPoint point) =>
      _done(() => _source.shareLocation(point.latitude, point.longitude));

  @override
  Future<Either<Failure, RiderStats>> getStats() =>
      guardRequest(_source.getStats);

  @override
  Future<Either<Failure, bool>> isOnline() => guardRequest(_source.isOnline);

  @override
  Future<Either<Failure, bool>> setOnline(bool online) =>
      guardRequest(() => _source.setOnline(online));

  @override
  Future<Either<Failure, Unit>> offerPrice(
    String orderId,
    int extraInPiasters,
  ) => _done(() => _source.offerPrice(orderId, extraInPiasters));

  @override
  Future<Either<Failure, Unit>> withdrawPrice(String orderId) =>
      _done(() => _source.withdrawPrice(orderId));

  @override
  Future<Either<Failure, Unit>> rateCustomer(String orderId, int stars) =>
      _done(() => _source.rateCustomer(orderId, stars));

  @override
  Future<Either<Failure, Unit>> setPurchase(
    String orderId,
    int amountInPiasters,
    Uint8List receipt,
  ) => _done(() => _source.setPurchase(orderId, amountInPiasters, receipt));

  @override
  Future<Either<Failure, List<RiderRating>>> getRatings() =>
      guardRequest(_source.getRatings);

  @override
  Future<Either<Failure, RiderWallet>> getWallet() =>
      guardRequest(_source.getWallet);

  @override
  Future<Either<Failure, List<LedgerEntry>>> getLedger() =>
      guardRequest(_source.getLedger);

  @override
  Future<Either<Failure, RiderWalletStats>> getWalletStats(
    StatsPeriod period,
  ) => guardRequest(() => _source.getWalletStats(period));

  @override
  Future<Either<Failure, Unit>> requestWithdrawal(int amountInPiasters) =>
      guardRequest(() async {
        await _source.requestWithdrawal(amountInPiasters);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> cancelWithdrawal() => guardRequest(() async {
    await _source.cancelWithdrawal();
    return unit;
  });
}
