import 'package:hetta/features/admin/domain/entities/delivery_stats.dart';
import 'package:hetta/features/admin/domain/entities/delivery_pricing.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/domain/entities/finance_entry.dart';
import 'package:hetta/features/admin/domain/repositories/admin_finance_repository.dart';
import 'package:hetta/features/admin/domain/entities/wallet_settings.dart';
import 'package:hetta/features/admin/domain/entities/withdrawal_request.dart';

class GetFinanceEntriesUseCase {
  const GetFinanceEntriesUseCase(this._repository);

  final AdminFinanceRepository _repository;

  Future<Either<Failure, List<FinanceEntry>>> call({
    bool flaggedOnly = false,
  }) => _repository.getEntries(flaggedOnly: flaggedOnly);
}

/// A positive amount a rider handed in.
class RecordSettlementUseCase {
  const RecordSettlementUseCase(this._repository);

  final AdminFinanceRepository _repository;

  Future<Either<Failure, Unit>> call(
    String riderId, {
    required int amountInPiasters,
    String note = '',
  }) {
    if (riderId.isEmpty || amountInPiasters <= 0) {
      return Future.value(const Left(ValidationFailure('Invalid amount.')));
    }
    return _repository.recordSettlement(
      riderId,
      amountInPiasters: amountInPiasters,
      note: note.trim(),
    );
  }
}

class GetDeliveryPricingUseCase {
  const GetDeliveryPricingUseCase(this._repository);

  final AdminFinanceRepository _repository;

  Future<Either<Failure, DeliveryPricing>> call() => _repository.getPricing();
}

/// Saves the pricing when every amount is valid and min <= max.
class SaveDeliveryPricingUseCase {
  const SaveDeliveryPricingUseCase(this._repository);

  final AdminFinanceRepository _repository;

  Future<Either<Failure, Unit>> call(DeliveryPricing pricing) {
    if (!pricing.isValid) {
      return Future.value(const Left(ValidationFailure('Invalid pricing.')));
    }
    return _repository.savePricing(pricing);
  }
}

class GetWalletSettingsUseCase {
  const GetWalletSettingsUseCase(this._repository);

  final AdminFinanceRepository _repository;

  Future<Either<Failure, WalletSettings>> call() =>
      _repository.getWalletSettings();
}

/// Saves the wallet rules when the limit is zero or below and the days
/// are within bounds.
class SaveWalletSettingsUseCase {
  const SaveWalletSettingsUseCase(this._repository);

  final AdminFinanceRepository _repository;

  Future<Either<Failure, Unit>> call(WalletSettings settings) {
    if (!settings.isValid) {
      return Future.value(
        const Left(ValidationFailure('Invalid wallet settings.')),
      );
    }
    return _repository.saveWalletSettings(settings);
  }
}

/// The admin's delivery statistics for a period.
class GetDeliveryStatsUseCase {
  const GetDeliveryStatsUseCase(this._repository);

  final AdminFinanceRepository _repository;

  Future<Either<Failure, DeliveryStats>> call(StatsPeriod period) =>
      _repository.getStats(period);
}

class GetWithdrawalsUseCase {
  const GetWithdrawalsUseCase(this._repository);

  final AdminFinanceRepository _repository;

  Future<Either<Failure, List<WithdrawalRequest>>> call({
    bool pendingOnly = true,
  }) => _repository.getWithdrawals(pendingOnly: pendingOnly);
}

/// Approves or refuses a waiting withdrawal. An approval must still fit
/// the rider's wallet.
class DecideWithdrawalUseCase {
  const DecideWithdrawalUseCase(this._repository);

  final AdminFinanceRepository _repository;

  Future<Either<Failure, Unit>> call(
    WithdrawalRequest request, {
    required bool approve,
    String note = '',
  }) {
    if (request.status != WithdrawalStatus.pending ||
        (approve && !request.fitsBalance)) {
      return Future.value(const Left(ValidationFailure('withdrawal')));
    }
    return _repository.decideWithdrawal(
      request.id,
      approve: approve,
      note: note.trim(),
    );
  }
}
