import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/auth/presentation/login_failure_message.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_resend_cubit.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_resend_state.dart';
import 'package:material_ui/material_ui.dart';

/// "Resend code", disabled with a countdown until the cooldown ends. Shows a
/// toast when a new code was sent or when sending failed.
class ResendOtpButton extends StatelessWidget {
  const ResendOtpButton({
    super.key,
    required this.email,
    required this.disabled,
  });

  final String email;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<OtpResendCubit, OtpResendState>(
      listenWhen: (OtpResendState previous, OtpResendState current) =>
          current.resent || current.failure != null,
      listener: (BuildContext context, OtpResendState state) {
        final Failure? failure = state.failure;
        if (failure == null) {
          AppSnackBar.success(context, l10n.otpResent);
        } else {
          AppSnackBar.error(context, loginFailureMessage(l10n, failure));
        }
      },
      builder: (BuildContext context, OtpResendState state) => TextButton(
        onPressed: disabled || !state.canResend
            ? null
            : () => context.read<OtpResendCubit>().resend(email),
        child: Text(
          state.secondsLeft > 0
              ? l10n.otpResendIn(state.secondsLeft)
              : l10n.resendOtp,
        ),
      ),
    );
  }
}
