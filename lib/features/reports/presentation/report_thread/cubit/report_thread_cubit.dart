import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/reports/data/reports_service.dart';
import 'package:hetta/features/reports/domain/entities/money_decision.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_state.dart';

/// ViewModel for one report's thread: live messages, replies and status.
final class ReportThreadCubit extends Cubit<ReportThreadState> {
  ReportThreadCubit() : super(const ReportThreadState());

  final ReportsService _service = ReportsService();
  StreamSubscription<List<ReportMessage>>? _subscription;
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
    _subscription = _service.watch(reportId).listen(
      (messages) => emit(state.copyWith(isLoading: false, messages: messages)),
      onError: (Object error) =>
          emit(state.copyWith(isLoading: false, failure: toFailure(error))),
    );
  }

  Future<bool> reply(String body) async {
    if (state.isSending) return false;
    emit(state.copyWith(isSending: true));
    try {
      await _service.reply(_id, body);
      if (isClosed) return false;
      emit(state.copyWith(isSending: false));
      return true;
    } catch (error) {
      if (isClosed) return false;
      emit(state.copyWith(isSending: false, failure: toFailure(error)));
      return false;
    }
  }

  Future<void> setStatus(ReportStatus status) async {
    try {
      await _service.setStatus(_id, status);
      if (!isClosed) emit(state.copyWith(status: status));
    } catch (error) {
      if (!isClosed) emit(state.copyWith(failure: toFailure(error)));
    }
  }

  Future<Failure?> decide(MoneyDecision decision) async {
    if (state.isDeciding || state.decided) return null;
    emit(state.copyWith(isDeciding: true));
    try {
      await _service.decide(_id, decision);
      if (isClosed) return null;
      emit(
        state.copyWith(
          isDeciding: false,
          decided: true,
          status: ReportStatus.resolved,
        ),
      );
      return null;
    } catch (error) {
      if (isClosed) return null;
      emit(state.copyWith(isDeciding: false));
      return toFailure(error);
    }
  }

  Future<Failure?> giveCredit(int amountInPiasters) async {
    if (state.isCompensating) return null;
    emit(state.copyWith(isCompensating: true));
    try {
      await _service.giveCredit(_id, amountInPiasters);
      if (isClosed) return null;
      emit(
        state.copyWith(
          isCompensating: false,
          creditGivenInPiasters: amountInPiasters,
        ),
      );
      return null;
    } catch (error) {
      if (isClosed) return null;
      emit(state.copyWith(isCompensating: false));
      return toFailure(error);
    }
  }

  Future<Failure?> sendCode(int percentOff) async {
    if (state.isCompensating) return null;
    emit(state.copyWith(isCompensating: true));
    try {
      final String code = await _service.sendCode(_id, percentOff);
      if (isClosed) return null;
      emit(state.copyWith(isCompensating: false, codeGiven: code));
      return null;
    } catch (error) {
      if (isClosed) return null;
      emit(state.copyWith(isCompensating: false));
      return toFailure(error);
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
