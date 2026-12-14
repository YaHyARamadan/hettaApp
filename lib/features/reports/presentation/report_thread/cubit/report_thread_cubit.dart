import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/reports/domain/entities/money_decision.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/domain/usecases/reports_usecases.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_state.dart';

/// ViewModel for one report's thread: live messages, replies and, for
/// staff, the status.
final class ReportThreadCubit extends Cubit<ReportThreadState> {
  ReportThreadCubit(
    this._watch,
    this._reply,
    this._setStatus,
    this._decide, [
    this._giveCredit,
    this._sendCode,
  ]) : super(const ReportThreadState());

  final WatchReportUseCase _watch;
  final ReplyToReportUseCase _reply;
  final SetReportStatusUseCase _setStatus;
  final DecideMoneyReportUseCase _decide;
  final GiveCreditUseCase? _giveCredit;
  final SendDiscountCodeUseCase? _sendCode;
  StreamSubscription<dynamic>? _subscription;
  String _id = '';

  void open(
    String reportId,
    ReportStatus status, {
    bool decided = false,
    int creditGivenInPiasters = 0,
    String codeGiven = '',
  }) {
    _id = reportId;
    emit(
      state.copyWith(
        status: status,
        decided: decided,
        creditGivenInPiasters: creditGivenInPiasters,
        codeGiven: codeGiven,
      ),
    );
    _subscription?.cancel();
    _subscription = _watch(reportId).listen(
      (result) => result.fold(
        (failure) => emit(state.copyWith(isLoading: false, failure: failure)),
        (messages) =>
            emit(state.copyWith(isLoading: false, messages: messages)),
      ),
    );
  }

  Future<bool> reply(String body) async {
    if (state.isSending) return false;
    emit(state.copyWith(isSending: true));
    final result = await _reply(_id, body);
    if (isClosed) return false;
    emit(
      state.copyWith(isSending: false, failure: result.getLeft().toNullable()),
    );
    return result.isRight();
  }

  Future<void> setStatus(ReportStatus status) async {
    final result = await _setStatus(_id, status);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (_) => emit(state.copyWith(status: status)),
    );
  }

  /// The admin's decision on a money report; null when it went through.
  Future<Failure?> decide(MoneyDecision decision) async {
    if (state.isDeciding || state.decided) return null;
    emit(state.copyWith(isDeciding: true));
    final result = await _decide(_id, decision);
    if (isClosed) return null;
    final Failure? failure = result.getLeft().toNullable();
    emit(
      state.copyWith(
        isDeciding: false,
        decided: failure == null,
        status: failure == null ? ReportStatus.resolved : null,
      ),
    );
    return failure;
  }

  /// Customer service: Hetta credit for the customer; null when given.
  Future<Failure?> giveCredit(int amountInPiasters) async {
    final GiveCreditUseCase? give = _giveCredit;
    if (give == null || state.isCompensating) return null;
    emit(state.copyWith(isCompensating: true));
    final result = await give(_id, amountInPiasters);
    if (isClosed) return null;
    emit(
      state.copyWith(
        isCompensating: false,
        creditGivenInPiasters: result.isRight() ? amountInPiasters : null,
      ),
    );
    return result.getLeft().toNullable();
  }

  /// Customer service: a one-time code for the customer; null when sent.
  Future<Failure?> sendCode(int percentOff) async {
    final SendDiscountCodeUseCase? send = _sendCode;
    if (send == null || state.isCompensating) return null;
    emit(state.copyWith(isCompensating: true));
    final result = await send(_id, percentOff);
    if (isClosed) return null;
    emit(
      state.copyWith(
        isCompensating: false,
        codeGiven: result.getRight().toNullable(),
      ),
    );
    return result.getLeft().toNullable();
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
