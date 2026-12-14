import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/domain/entities/rider_rating.dart';
import 'package:hetta/features/rider/domain/entities/rider_stats.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/features/rider/domain/repositories/rider_repository.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

class GetRiderOrdersUseCase {
  const GetRiderOrdersUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, List<StaffOrder>>> call() => _repository.getOrders();
}

class ClaimOrderUseCase {
  const ClaimOrderUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call(
    String orderId, {
    int extraFeeInPiasters = 0,
  }) => _repository.claim(orderId, extraFeeInPiasters: extraFeeInPiasters);
}

/// Marks the step after the one the order is on. Steps cannot be skipped
/// or repeated, so an order that is already delivered fails here.
class MarkRiderStepUseCase {
  const MarkRiderStepUseCase(this._repository);

  final RiderRepository _repository;

  /// Picking up and delivering need [photo]: the order at the restaurant,
  /// then at the customer's door.
  Future<Either<Failure, Unit>> call(StaffOrder order, {Uint8List? photo}) {
    final RiderStep? next = order.riderStep.next;
    if (next == null || !order.assignedToMe) {
      return Future.value(const Left(ValidationFailure('No next step.')));
    }
    if (next == RiderStep.pickedUp && order.needsPurchase) {
      return Future.value(const Left(ValidationFailure('purchase')));
    }
    final bool needsPhoto =
        next == RiderStep.pickedUp || next == RiderStep.delivered;
    if (needsPhoto && (photo == null || photo.isEmpty)) {
      return Future.value(const Left(ValidationFailure('photo')));
    }
    return _repository.markStep(order.id, next, photo: photo);
  }
}

class GetRiderStatsUseCase {
  const GetRiderStatsUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, RiderStats>> call() => _repository.getStats();
}

class ShareRiderLocationUseCase {
  const ShareRiderLocationUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call(GeoPoint point) =>
      _repository.shareLocation(point);
}

class RejectOrderUseCase {
  const RejectOrderUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call(String orderId) =>
      _repository.reject(orderId);
}

class GetRiderOnlineUseCase {
  const GetRiderOnlineUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, bool>> call() => _repository.isOnline();
}

/// Goes online or offline. Switching to the customer's side goes offline.
class SetRiderOnlineUseCase {
  const SetRiderOnlineUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, bool>> call(bool online) =>
      _repository.setOnline(online);
}

/// Takes an open order for a higher price, before taking it. The customer
/// answers; the order waits for them at most 10 minutes. The raise is at
/// least [minRaise] and at most [maxRaise] (the database checks it against
/// the company's own limit as well).
class OfferPriceUseCase {
  const OfferPriceUseCase(this._repository);

  final RiderRepository _repository;

  static const int minRaise = 100;
  static const int maxRaise = 100000;

  /// The raises a rider picks from, in piasters.
  static const List<int> choices = [500, 1000, 1500, 2000];

  Future<Either<Failure, Unit>> call(StaffOrder order, int extraInPiasters) {
    if (order.hasRider) {
      return Future.value(const Left(ValidationFailure('Already taken.')));
    }
    if (extraInPiasters < minRaise || extraInPiasters > maxRaise) {
      return Future.value(const Left(ValidationFailure('raise')));
    }
    return _repository.offerPrice(order.id, extraInPiasters);
  }
}

class WithdrawPriceUseCase {
  const WithdrawPriceUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call(StaffOrder order) {
    if (!order.isMyPendingOffer) {
      return Future.value(const Left(ValidationFailure('No open price.')));
    }
    return _repository.withdrawPrice(order.id);
  }
}

/// 1 to 5 stars for the customer, once the order is delivered.
class RateCustomerUseCase {
  const RateCustomerUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call(StaffOrder order, int stars) {
    if (stars < 1 || stars > 5) {
      return Future.value(const Left(ValidationFailure('rating')));
    }
    if (!order.isMine || order.status != OrderStatus.delivered) {
      return Future.value(const Left(ValidationFailure('Not delivered.')));
    }
    return _repository.rateCustomer(order.id, stars);
  }
}

/// What a private order cost at the shop, with the receipt's photo, before
/// the rider leaves with it. Between [minAmount] and [maxAmount] piasters,
/// as the database allows.
class SetPurchaseUseCase {
  const SetPurchaseUseCase(this._repository);

  final RiderRepository _repository;

  static const int minAmount = 100;
  static const int maxAmount = 10000000;

  Future<Either<Failure, Unit>> call(
    StaffOrder order,
    int amountInPiasters,
    Uint8List? receipt,
  ) {
    if (!order.needsPurchase) {
      return Future.value(const Left(ValidationFailure('No purchase.')));
    }
    if (amountInPiasters < minAmount || amountInPiasters > maxAmount) {
      return Future.value(const Left(ValidationFailure('purchase amount')));
    }
    if (receipt == null || receipt.isEmpty) {
      return Future.value(const Left(ValidationFailure('photo')));
    }
    return _repository.setPurchase(order.id, amountInPiasters, receipt);
  }
}

class GetRiderRatingsUseCase {
  const GetRiderRatingsUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, List<RiderRating>>> call() => _repository.getRatings();
}

class GetRiderWalletUseCase {
  const GetRiderWalletUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, RiderWallet>> call() => _repository.getWallet();
}

class GetRiderLedgerUseCase {
  const GetRiderLedgerUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, List<LedgerEntry>>> call() => _repository.getLedger();
}

/// The rider's money over a period, for the wallet dashboard.
class GetRiderWalletStatsUseCase {
  const GetRiderWalletStatsUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, RiderWalletStats>> call(StatsPeriod period) =>
      _repository.getWalletStats(period);
}

/// Asks the admin to pay part or all of a positive wallet: at least
/// 1 EGP, no more than the balance, one request at a time and no sooner
/// than the admin's days between withdrawals.
class RequestWithdrawalUseCase {
  const RequestWithdrawalUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call(
    RiderWallet wallet,
    int amountInPiasters, {
    DateTime? now,
  }) {
    if (!wallet.canWithdraw(now ?? DateTime.now())) {
      return Future.value(const Left(ValidationFailure('withdraw')));
    }
    if (amountInPiasters < RiderWallet.minWithdrawalInPiasters ||
        amountInPiasters > wallet.balanceInPiasters) {
      return Future.value(const Left(ValidationFailure('amount')));
    }
    return _repository.requestWithdrawal(amountInPiasters);
  }
}

class CancelWithdrawalUseCase {
  const CancelWithdrawalUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call() => _repository.cancelWithdrawal();
}
