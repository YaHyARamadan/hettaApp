import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';
import 'package:hetta/features/auth/presentation/login/cubit/login_state.dart';

final class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginInitial());

  Future<void> login({required String email, required String password}) async {
    if (state is LoginLoading) return;

    emit(const LoginLoading());
    try {
      final User user = await AppServices.auth.login(
        email: email,
        password: password,
      );
      if (isClosed) return;
      emit(LoginSuccess(user));
    } catch (error) {
      if (isClosed) return;
      emit(LoginFailureState(toFailure(error)));
    }
  }
}
