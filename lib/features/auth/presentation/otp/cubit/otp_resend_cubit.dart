import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_resend_state.dart';

/// ViewModel for the OTP screen's "resend code" button, with a cooldown so
/// codes can't be requested back to back.
final class OtpResendCubit extends Cubit<OtpResendState> {
  OtpResendCubit() : super(const OtpResendState());

  static const int cooldownSeconds = 60;

  Timer? _timer;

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
    try {
      await AppServices.auth.resendOtp(email: email);
      if (isClosed) return;
      startCooldown();
      emit(OtpResendState(secondsLeft: state.secondsLeft, resent: true));
    } catch (error) {
      if (isClosed) return;
      emit(OtpResendState(failure: toFailure(error)));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
