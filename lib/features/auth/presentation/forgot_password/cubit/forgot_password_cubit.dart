import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/auth/domain/usecases/password_reset_usecases.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_state.dart';

/// ViewModel for "Forgot password?": ask for the email, then tell the user
/// to open the link in it.
final class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._request) : super(const ForgotPasswordState());

  final RequestPasswordResetUseCase _request;

  Future<void> sendLink(String email) async {
    if (state.isBusy) return;
    emit(ForgotPasswordState(email: email, isBusy: true));
    final result = await _request(email);
    if (isClosed) return;
    result.fold(
      (failure) => emit(ForgotPasswordState(email: email, failure: failure)),
      (_) => emit(
        ForgotPasswordState(step: ForgotPasswordStep.sent, email: email),
      ),
    );
  }

  /// Back to the email step, to use another address.
  void changeEmail() => emit(const ForgotPasswordState());
}
