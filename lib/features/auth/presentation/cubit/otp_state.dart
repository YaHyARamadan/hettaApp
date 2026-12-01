import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';

sealed class OtpState extends Equatable {
  const OtpState();

  @override
  List<Object?> get props => [];
}

final class OtpInitial extends OtpState {
  const OtpInitial();
}

final class OtpLoading extends OtpState {
  const OtpLoading();
}

final class OtpSuccess extends OtpState {
  const OtpSuccess(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

final class OtpFailureState extends OtpState {
  const OtpFailureState(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
