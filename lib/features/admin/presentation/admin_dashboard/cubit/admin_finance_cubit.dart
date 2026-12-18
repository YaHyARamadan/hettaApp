import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_finance_service.dart';
import 'package:hetta/features/admin/domain/entities/finance_entry.dart';

final class AdminFinanceCubit extends LoadCubit<List<FinanceEntry>> {
  AdminFinanceCubit();

  final AdminFinanceService _service = AdminFinanceService();
  bool _flaggedOnly = false;

  bool get flaggedOnly => _flaggedOnly;

  @override
  Future<List<FinanceEntry>> request() =>
      _service.getEntries(flaggedOnly: _flaggedOnly);

  Future<void> showFlaggedOnly(bool value) {
    _flaggedOnly = value;
    return load();
  }

  Future<Failure?> settle(
    String riderId, {
    required int amountInPiasters,
    String note = '',
  }) async {
    try {
      await _service.recordSettlement(
        riderId,
        amountInPiasters: amountInPiasters,
        note: note,
      );
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      if (!isClosed) await load(silent: true);
      return toFailure(error);
    }
  }
}
