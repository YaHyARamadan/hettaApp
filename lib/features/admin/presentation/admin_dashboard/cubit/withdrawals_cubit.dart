import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_finance_service.dart';
import 'package:hetta/features/admin/domain/entities/withdrawal_request.dart';

final class WithdrawalsCubit extends LoadCubit<List<WithdrawalRequest>> {
  WithdrawalsCubit();

  final AdminFinanceService _service = AdminFinanceService();

  @override
  Future<List<WithdrawalRequest>> request() => _service.getWithdrawals();

  Future<Failure?> decide(
    WithdrawalRequest withdrawal, {
    required bool approve,
    String note = '',
  }) async {
    try {
      await _service.decideWithdrawal(withdrawal, approve: approve, note: note);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      if (!isClosed) await load(silent: true);
      return toFailure(error);
    }
  }
}
