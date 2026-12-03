import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';

enum ForgotPasswordStep { email, sent }

final class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.step = ForgotPasswordStep.email,
    this.email = '',
    this.isBusy = false,
    this.failure,
  });

  final ForgotPasswordStep step;
  final String email;
  final bool isBusy;
  final Failure? failure;

  @override
  List<Object?> get props => [step, email, isBusy, failure];
}
