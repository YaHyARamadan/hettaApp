import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/finance_entry.dart';
import 'package:hetta/features/admin/domain/usecases/admin_finance_usecases.dart';

/// ViewModel for the money review: all records, or only those to check.
final class AdminFinanceCubit extends LoadCubit<List<FinanceEntry>> {
  AdminFinanceCubit(this._getEntries, this._settle);

  final GetFinanceEntriesUseCase _getEntries;
  final RecordSettlementUseCase _settle;
  bool _flaggedOnly = false;

  bool get flaggedOnly => _flaggedOnly;

  @override
  Future<Either<Failure, List<FinanceEntry>>> request() =>
      _getEntries(flaggedOnly: _flaggedOnly);

  Future<void> showFlaggedOnly(bool value) {
    _flaggedOnly = value;
    return load();
  }

  /// Records money [riderId] handed in, then reloads.
  Future<Failure?> settle(
    String riderId, {
    required int amountInPiasters,
    String note = '',
  }) async {
    final result = await _settle(
      riderId,
      amountInPiasters: amountInPiasters,
      note: note,
    );
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }
}
