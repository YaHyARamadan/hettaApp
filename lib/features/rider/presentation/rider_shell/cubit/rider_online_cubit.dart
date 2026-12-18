import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/rider/data/rider_service.dart';
import 'package:hetta/features/rider/presentation/rider_shell/cubit/rider_online_state.dart';

/// ViewModel for the rider's Go online / Go offline switch.
final class RiderOnlineCubit extends Cubit<RiderOnlineState> {
  RiderOnlineCubit() : super(const RiderOnlineState());

  final RiderService _service = RiderService();

  Future<void> load() async {
    try {
      final bool online = await _service.isOnline();
      if (isClosed) return;
      emit(state.copyWith(online: online, known: true));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(known: true));
    }
  }

  Future<Failure?> set(bool online) async {
    if (state.busy) return null;
    emit(state.copyWith(busy: true));
    try {
      final bool now = await _service.setOnline(online);
      if (isClosed) return null;
      emit(RiderOnlineState(online: now, known: true));
      return null;
    } catch (error) {
      if (isClosed) return null;
      emit(state.copyWith(busy: false));
      return toFailure(error);
    }
  }
}
