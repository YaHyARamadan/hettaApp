import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/withdrawal_request.dart';
import 'package:hetta/features/admin/domain/usecases/admin_finance_usecases.dart';

/// ViewModel for the riders' withdrawal requests waiting for the admin.
final class WithdrawalsCubit extends LoadCubit<List<WithdrawalRequest>> {
  WithdrawalsCubit(this._get, this._decide);

  final GetWithdrawalsUseCase _get;
  final DecideWithdrawalUseCase _decide;

  @override
  Future<Either<Failure, List<WithdrawalRequest>>> request() => _get();

  /// Approves or refuses [withdrawal], then reloads. Returns the failure,
  /// if any.
  Future<Failure?> decide(
    WithdrawalRequest withdrawal, {
    required bool approve,
    String note = '',
  }) async {
    final Either<Failure, Unit> result = await _decide(
      withdrawal,
      approve: approve,
      note: note,
    );
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }
}
