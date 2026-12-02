import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/auth/domain/usecases/resend_otp_usecase.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_resend_state.dart';

/// ViewModel for the OTP screen's "resend code" button, with a cooldown so
/// codes can't be requested back to back.
final class OtpResendCubit extends Cubit<OtpResendState> {
  OtpResendCubit(this._resendOtp) : super(const OtpResendState());

  static const int cooldownSeconds = 60;

  final ResendOtpUseCase _resendOtp;
  Timer? _timer;

  /// Starts the cooldown. Called when the screen opens, since a code was
  /// just sent.
  void startCooldown() {
    _timer?.cancel();
    emit(const OtpResendState(secondsLeft: cooldownSeconds));
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      final int left = state.secondsLeft - 1;
      if (left <= 0) timer.cancel();
      emit(OtpResendState(secondsLeft: left < 0 ? 0 : left));
    });
  }

  Future<void> resend(String email) async {
    if (!state.canResend) return;
    emit(const OtpResendState(isSending: true));
    final result = await _resendOtp(email: email);
    if (isClosed) return;
    result.fold((failure) => emit(OtpResendState(failure: failure)), (_) {
      startCooldown();
      emit(OtpResendState(secondsLeft: state.secondsLeft, resent: true));
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
