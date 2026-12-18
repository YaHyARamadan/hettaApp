import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/presentation/change_password/cubit/change_password_state.dart';

/// ViewModel for the change password sheet.
final class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit() : super(const ChangePasswordState());

  /// Supabase's own default minimum is six characters.
  static const int minLength = 6;

  Future<void> submit(String password, String confirm) async {
    if (state.isSaving) return;
    if (password.length < minLength) {
      emit(const ChangePasswordState(problem: PasswordProblem.tooShort));
      return;
    }
    if (password != confirm) {
      emit(const ChangePasswordState(problem: PasswordProblem.mismatch));
      return;
    }
    emit(const ChangePasswordState(isSaving: true));
    try {
      await AppServices.auth.changePassword(password);
      if (isClosed) return;
      emit(const ChangePasswordState(done: true));
    } catch (error) {
      if (isClosed) return;
      emit(ChangePasswordState(failure: toFailure(error)));
    }
  }
}
