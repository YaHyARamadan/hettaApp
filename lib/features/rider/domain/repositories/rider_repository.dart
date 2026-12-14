import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/domain/entities/rider_rating.dart';
import 'package:hetta/features/rider/domain/entities/rider_stats.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

/// A rider's work: open orders to take and their own deliveries.
abstract interface class RiderRepository {
  Future<Either<Failure, List<StaffOrder>>> getOrders();

  /// Takes an open order. Fails when another rider took it first.
  Future<Either<Failure, Unit>> claim(
    String orderId, {
    int extraFeeInPiasters = 0,
  });

  /// Hides an open order from this rider.
  Future<Either<Failure, Unit>> reject(String orderId);

  /// Marks the next step of an order the rider carries: at the restaurant,
  /// picked up, at the door, delivered. It shows in the customer's timeline
  /// and the order chat.
  /// Picking up and delivering need [photo]: the order as it left the
  /// restaurant, then at the customer's door.
  Future<Either<Failure, Unit>> markStep(
    String orderId,
    RiderStep step, {
    Uint8List? photo,
  });

  /// Shares where the rider is, so customers can follow them on the map.
  Future<Either<Failure, Unit>> shareLocation(GeoPoint point);

  /// The rider's rating and deliveries.
  Future<Either<Failure, RiderStats>> getStats();

  /// Whether the rider receives orders now.
  Future<Either<Failure, bool>> isOnline();

  /// Goes online or offline. Offline riders see no open orders or requests
  /// and are not told about new ones.
  Future<Either<Failure, bool>> setOnline(bool online);

  /// Takes an open order for its price plus [extraInPiasters]. The order is
  /// held for the rider until the customer answers (10 minutes at most).
  Future<Either<Failure, Unit>> offerPrice(String orderId, int extraInPiasters);

  /// Takes back the price the rider asked; the order is open again.
  Future<Either<Failure, Unit>> withdrawPrice(String orderId);

  /// Rates the customer of an order the rider delivered, 1 to 5.
  Future<Either<Failure, Unit>> rateCustomer(String orderId, int stars);

  /// Records what a private order cost at the shop, with a photo of the
  /// receipt. The customer's total becomes that plus the delivery.
  Future<Either<Failure, Unit>> setPurchase(
    String orderId,
    int amountInPiasters,
    Uint8List receipt,
  );

  /// Every rating the rider got and gave, newest first.
  Future<Either<Failure, List<RiderRating>>> getRatings();

  Future<Either<Failure, RiderWallet>> getWallet();

  /// The rider's latest statement lines, newest first.
  Future<Either<Failure, List<LedgerEntry>>> getLedger();

  /// The rider's money over [period], for the wallet dashboard.
  Future<Either<Failure, RiderWalletStats>> getWalletStats(StatsPeriod period);

  /// Asks the admin to pay [amountInPiasters] out of the wallet.
  Future<Either<Failure, Unit>> requestWithdrawal(int amountInPiasters);

  /// Takes back the withdrawal waiting for the admin.
  Future<Either<Failure, Unit>> cancelWithdrawal();
}
