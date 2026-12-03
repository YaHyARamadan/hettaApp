import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:hetta/features/auth/presentation/change_password/cubit/change_password_state.dart';

/// ViewModel for the change password sheet.
final class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit(this._changePassword)
    : super(const ChangePasswordState());

  final ChangePasswordUseCase _changePassword;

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
    final result = await _changePassword(password);
    if (isClosed) return;
    result.fold(
      (failure) => emit(ChangePasswordState(failure: failure)),
      (_) => emit(const ChangePasswordState(done: true)),
    );
  }
}
