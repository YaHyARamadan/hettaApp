import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/domain/usecases/reports_usecases.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_state.dart';

/// ViewModel for one report's thread: live messages, replies and, for
/// staff, the status.
final class ReportThreadCubit extends Cubit<ReportThreadState> {
  ReportThreadCubit(this._watch, this._reply, this._setStatus)
    : super(const ReportThreadState());

  final WatchReportUseCase _watch;
  final ReplyToReportUseCase _reply;
  final SetReportStatusUseCase _setStatus;
  StreamSubscription<dynamic>? _subscription;
  String _id = '';

  void open(String reportId, ReportStatus status) {
    _id = reportId;
    emit(state.copyWith(status: status));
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

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
