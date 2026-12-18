import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_state.dart';

final class OtpCubit extends Cubit<OtpState> {
  OtpCubit() : super(const OtpInitial());

  String _code = '';

  void codeChanged(String code) {
    _code = code;
    if (state is OtpFailureState) emit(const OtpInitial());
  }

  Future<void> verify({required String email}) async {
    if (state is OtpLoading) return;

    emit(const OtpLoading());
    try {
      final User user = await AppServices.auth.verifyOtp(
        email: email,
        code: _code,
      );
      if (isClosed) return;
      emit(OtpSuccess(user));
    } catch (error) {
      if (isClosed) return;
      emit(OtpFailureState(toFailure(error)));
    }
  }
}
