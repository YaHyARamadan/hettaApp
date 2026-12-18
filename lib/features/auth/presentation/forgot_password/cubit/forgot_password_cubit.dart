import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_state.dart';

/// ViewModel for "Forgot password?": ask for the email, then tell the user
/// to open the link in it.
final class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit() : super(const ForgotPasswordState());

  Future<void> sendLink(String email) async {
    if (state.isBusy) return;
    emit(ForgotPasswordState(email: email, isBusy: true));
    try {
      await AppServices.auth.requestPasswordReset(email);
      if (isClosed) return;
      emit(ForgotPasswordState(step: ForgotPasswordStep.sent, email: email));
    } catch (error) {
      if (isClosed) return;
      emit(ForgotPasswordState(email: email, failure: toFailure(error)));
    }
  }

  /// Back to the email step, to use another address.
  void changeEmail() => emit(const ForgotPasswordState());
}
