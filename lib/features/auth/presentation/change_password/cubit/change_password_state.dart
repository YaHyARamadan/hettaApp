import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';

enum PasswordProblem { tooShort, mismatch }

final class ChangePasswordState extends Equatable {
  const ChangePasswordState({
    this.isSaving = false,
    this.problem,
    this.failure,
    this.done = false,
  });

  final bool isSaving;
  final PasswordProblem? problem;
  final Failure? failure;
  final bool done;

  @override
  List<Object?> get props => [isSaving, problem, failure, done];
}
