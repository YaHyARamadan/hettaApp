import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/features/rider/presentation/rider_shell/cubit/rider_online_state.dart';

/// ViewModel for the rider's Go online / Go offline switch.
final class RiderOnlineCubit extends Cubit<RiderOnlineState> {
  RiderOnlineCubit(this._get, this._set) : super(const RiderOnlineState());

  final GetRiderOnlineUseCase _get;
  final SetRiderOnlineUseCase _set;

  Future<void> load() async {
    final result = await _get();
    if (isClosed) return;
    result.fold(
      (_) => emit(state.copyWith(known: true)),
      (online) => emit(state.copyWith(online: online, known: true)),
    );
  }

  /// Goes online or offline; returns the failure, if any.
  Future<Failure?> set(bool online) async {
    if (state.busy) return null;
    emit(state.copyWith(busy: true));
    final result = await _set(online);
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state.copyWith(busy: false));
        return failure;
      },
      (now) {
        emit(RiderOnlineState(online: now, known: true));
        return null;
      },
    );
  }
}
