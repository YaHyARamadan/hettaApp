import 'package:hetta/features/admin/domain/entities/delivery_stats.dart';
import 'package:hetta/features/admin/domain/entities/delivery_pricing.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/admin/data/datasources/admin_finance_datasource.dart';
import 'package:hetta/features/admin/domain/entities/finance_entry.dart';
import 'package:hetta/features/admin/domain/entities/wallet_settings.dart';
import 'package:hetta/features/admin/domain/entities/withdrawal_request.dart';
import 'package:hetta/features/admin/domain/repositories/admin_finance_repository.dart';

final class AdminFinanceRepositoryImpl implements AdminFinanceRepository {
  const AdminFinanceRepositoryImpl(this._source);

  final AdminFinanceDataSource _source;

  @override
  Future<Either<Failure, List<FinanceEntry>>> getEntries({
    bool flaggedOnly = false,
  }) => guardRequest(() => _source.entries(flaggedOnly: flaggedOnly));

  @override
  Future<Either<Failure, Unit>> recordSettlement(
    String riderId, {
    required int amountInPiasters,
    String note = '',
  }) => guardRequest(() async {
    await _source.settle(riderId, amountInPiasters, note);
    return unit;
  });

  @override
  Future<Either<Failure, DeliveryPricing>> getPricing() =>
      guardRequest(_source.pricing);

  @override
  Future<Either<Failure, Unit>> savePricing(DeliveryPricing pricing) =>
      guardRequest(() async {
        await _source.savePricing(pricing);
        return unit;
      });

  @override
  Future<Either<Failure, WalletSettings>> getWalletSettings() =>
      guardRequest(_source.walletSettings);

  @override
  Future<Either<Failure, Unit>> saveWalletSettings(WalletSettings settings) =>
      guardRequest(() async {
        await _source.saveWalletSettings(settings);
        return unit;
      });

  @override
  Future<Either<Failure, DeliveryStats>> getStats(
    StatsPeriod period,
  ) => guardRequest(() async {
    final (DateTime from, DateTime to) = period.rangeEndingAt(DateTime.now());
    return DeliveryStats(period: period, riders: await _source.stats(from, to));
  });

  @override
  Future<Either<Failure, List<WithdrawalRequest>>> getWithdrawals({
    bool pendingOnly = true,
  }) => guardRequest(() => _source.withdrawals(pendingOnly: pendingOnly));

  @override
  Future<Either<Failure, Unit>> decideWithdrawal(
    String requestId, {
    required bool approve,
    String note = '',
  }) => guardRequest(() async {
    await _source.decideWithdrawal(requestId, approve, note);
    return unit;
  });
}
