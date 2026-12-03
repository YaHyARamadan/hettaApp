import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_state.dart';

final class OtpCubit extends Cubit<OtpState> {
  OtpCubit(this._verifyOtpUseCase) : super(const OtpInitial());

  final VerifyOtpUseCase _verifyOtpUseCase;
  String _code = '';

  void codeChanged(String code) {
    _code = code;
    if (state is OtpFailureState) emit(const OtpInitial());
  }

  Future<void> verify({required String email}) async {
    if (state is OtpLoading) return;

    emit(const OtpLoading());
    final result = await _verifyOtpUseCase(email: email, code: _code);
    // The screen may have been left while the request ran.
    if (isClosed) return;
    result.fold(
      (failure) => emit(OtpFailureState(failure)),
      (user) => emit(OtpSuccess(user)),
    );
  }
}
