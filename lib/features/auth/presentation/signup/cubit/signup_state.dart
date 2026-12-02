import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';

sealed class SignupState extends Equatable {
  const SignupState();

  @override
  List<Object?> get props => [];
}

final class SignupInitial extends SignupState {
  const SignupInitial();
}

final class SignupLoading extends SignupState {
  const SignupLoading();
}

final class SignupSuccess extends SignupState {
  const SignupSuccess(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

final class SignupFailureState extends SignupState {
  const SignupFailureState(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
