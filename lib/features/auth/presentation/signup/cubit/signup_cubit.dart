import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/presentation/signup/cubit/signup_state.dart';

final class SignupCubit extends Cubit<SignupState> {
  SignupCubit() : super(const SignupInitial());

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (state is SignupLoading) return;

    emit(const SignupLoading());
    try {
      await AppServices.auth.register(
        name: name,
        email: email,
        password: password,
      );
      if (isClosed) return;
      emit(SignupSuccess(email));
    } catch (error) {
      if (isClosed) return;
      emit(SignupFailureState(toFailure(error)));
    }
  }
}
