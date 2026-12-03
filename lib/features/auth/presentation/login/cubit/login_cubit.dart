import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/auth/domain/usecases/login_usecase.dart';
import 'package:hetta/features/auth/presentation/login/cubit/login_state.dart';

final class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._loginUseCase) : super(const LoginInitial());

  final LoginUseCase _loginUseCase;

  Future<void> login({required String email, required String password}) async {
    if (state is LoginLoading) return;

    emit(const LoginLoading());
    final result = await _loginUseCase(email: email, password: password);
    // The screen may have been left while the request ran.
    if (isClosed) return;
    result.fold(
      (failure) => emit(LoginFailureState(failure)),
      (user) => emit(LoginSuccess(user)),
    );
  }
}
