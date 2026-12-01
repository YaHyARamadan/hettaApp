import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/features/auth/presentation/cubit/otp_cubit.dart';
import 'package:hetta/features/auth/presentation/cubit/otp_resend_cubit.dart';
import 'package:hetta/features/auth/presentation/cubit/otp_resend_state.dart';
import 'package:hetta/features/auth/presentation/cubit/otp_state.dart';
import 'package:hetta/features/auth/presentation/login_failure_message.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinput/pinput.dart';

const String _otpMascotAsset = 'assets/images/auth/otp_mascot.png';
const double _otpContentWidth = 256;

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key, this.email});

  final String? email;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<OtpCubit>(create: (_) => getIt<OtpCubit>()),
      BlocProvider<OtpResendCubit>(
        // A code was just sent, so the cooldown starts right away.
        create: (_) => getIt<OtpResendCubit>()..startCooldown(),
      ),
    ],
    child: _OtpView(email: email),
  );
}

class _OtpView extends StatelessWidget {
  const _OtpView({required this.email});

  final String? email;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    const PinTheme pinTheme = PinTheme(
      width: 58,
      height: 58,
      textStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.onPrimary,
      ),
      decoration: BoxDecoration(
        color: Color(0xE6FFFFFF),
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    );
    final PinTheme focusedPinTheme = pinTheme.copyWith(
      decoration: BoxDecoration(
        color: AppColors.onSecondary,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.onPrimary, width: 2),
      ),
    );

    return BlocConsumer<OtpCubit, OtpState>(
      listener: (BuildContext context, OtpState state) {
        if (state is OtpSuccess) {
          context.goNamed(RouteNames.home);
        } else if (state is OtpFailureState) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(loginFailureMessage(l10n, state.failure))),
            );
        }
      },
      builder: (BuildContext context, OtpState state) {
        final bool isLoading = state is OtpLoading;
        final bool hasError = state is OtpFailureState;

        return Scaffold(
          backgroundColor: AppColors.primary,
          body: SafeArea(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                child: Column(
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: IconButton(
                        onPressed: isLoading ? null : () => context.pop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const HettaLogo(
                      width: 112,
                      height: 82,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 220,
                      width: double.infinity,
                      child: Image.asset(
                        _otpMascotAsset,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.otpTitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.display.copyWith(
                        fontSize: 28,
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.otpSubtitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 15,
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 26),
                    SizedBox(
                      width: _otpContentWidth,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Pinput(
                          key: const ValueKey<String>('otp-input'),
                          length: 4,
                          autofocus: true,
                          enabled: !isLoading,
                          keyboardType: TextInputType.number,
                          onChanged: context.read<OtpCubit>().codeChanged,
                          separatorBuilder: (int index) =>
                              const SizedBox(width: 8),
                          defaultPinTheme: pinTheme,
                          focusedPinTheme: focusedPinTheme,
                          submittedPinTheme: focusedPinTheme,
                          errorText: hasError ? l10n.otpInvalid : null,
                          forceErrorState: hasError,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: _otpContentWidth,
                      child: AppButton(
                        label: l10n.otpButton,
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          context.read<OtpCubit>().verify(email: email ?? '');
                        },
                        isLoading: isLoading,
                        trailingIcon: Icons.arrow_forward_rounded,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _ResendButton(email: email ?? '', disabled: isLoading),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "Resend code", disabled with a countdown until the cooldown ends.
class _ResendButton extends StatelessWidget {
  const _ResendButton({required this.email, required this.disabled});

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
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                failure == null
                    ? l10n.otpResent
                    : loginFailureMessage(l10n, failure),
              ),
            ),
          );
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
