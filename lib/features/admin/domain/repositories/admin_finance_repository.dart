import 'package:hetta/features/admin/domain/entities/delivery_pricing.dart';
import 'package:hetta/features/admin/domain/entities/delivery_stats.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/domain/entities/finance_entry.dart';
import 'package:hetta/features/admin/domain/entities/wallet_settings.dart';
import 'package:hetta/features/admin/domain/entities/withdrawal_request.dart';

/// The money review: every payment riders recorded, and what they handed in.
abstract interface class AdminFinanceRepository {
  Future<Either<Failure, List<FinanceEntry>>> getEntries({
    bool flaggedOnly = false,
  });

  /// Money a rider handed to the company.
  Future<Either<Failure, Unit>> recordSettlement(
    String riderId, {
    required int amountInPiasters,
    String note = '',
  });

  /// The delivery pricing in force.
  Future<Either<Failure, DeliveryPricing>> getPricing();

  Future<Either<Failure, Unit>> savePricing(DeliveryPricing pricing);

  /// The riders' wallet rules.
  Future<Either<Failure, WalletSettings>> getWalletSettings();

  Future<Either<Failure, Unit>> saveWalletSettings(WalletSettings settings);

  /// Delivered orders in [period]: totals and per rider.
  Future<Either<Failure, DeliveryStats>> getStats(StatsPeriod period);

  /// Riders' withdrawal requests, only the waiting ones by default.
  Future<Either<Failure, List<WithdrawalRequest>>> getWithdrawals({
    bool pendingOnly = true,
  });

  /// Approves a waiting withdrawal (the admin paid it; it leaves the
  /// wallet) or refuses it. The rider is told either way, with [note].
  Future<Either<Failure, Unit>> decideWithdrawal(
    String requestId, {
    required bool approve,
    String note = '',
  });
}
