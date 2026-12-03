import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/auth/domain/usecases/register_usecase.dart';
import 'package:hetta/features/auth/presentation/signup/cubit/signup_state.dart';

final class SignupCubit extends Cubit<SignupState> {
  SignupCubit(this._registerUseCase) : super(const SignupInitial());

  final RegisterUseCase _registerUseCase;

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (state is SignupLoading) return;

    emit(const SignupLoading());
    final result = await _registerUseCase(
      name: name,
      email: email,
      password: password,
    );
    // The screen may have been left while the request ran.
    if (isClosed) return;
    result.fold(
      (failure) => emit(SignupFailureState(failure)),
      (_) => emit(SignupSuccess(email)),
    );
  }
}
