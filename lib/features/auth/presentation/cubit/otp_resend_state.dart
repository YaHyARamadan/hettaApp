import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';

/// The "resend code" button: how long until it can be used, whether a code
/// is being sent, and the outcome of the last attempt.
final class OtpResendState extends Equatable {
  const OtpResendState({
    this.secondsLeft = 0,
    this.isSending = false,
    this.resent = false,
    this.failure,
  });

  final int secondsLeft;
  final bool isSending;

  /// True right after a new code was sent.
  final bool resent;
  final Failure? failure;

  bool get canResend => secondsLeft == 0 && !isSending;

  @override
  List<Object?> get props => [secondsLeft, isSending, resent, failure];
}
