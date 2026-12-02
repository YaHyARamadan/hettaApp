import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/auth/presentation/login_failure_message.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_cubit.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_resend_cubit.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_state.dart';
import 'package:hetta/features/auth/presentation/otp/widgets/otp_actions.dart';
import 'package:hetta/features/auth/presentation/otp/widgets/otp_code_field.dart';
import 'package:hetta/features/auth/presentation/otp/widgets/otp_header.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:material_ui/material_ui.dart';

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
    return BlocConsumer<OtpCubit, OtpState>(
      listener: (BuildContext context, OtpState state) {
        if (state is OtpSuccess) {
          context.goNamed(RouteNames.home);
        } else if (state is OtpFailureState) {
          AppSnackBar.error(context, loginFailureMessage(l10n, state.failure));
        }
      },
      builder: (BuildContext context, OtpState state) {
        final bool isLoading = state is OtpLoading;
        return AuthScaffold(
          child: Column(
            children: [
              OtpHeader(isLoading: isLoading),
              OtpCodeField(
                isLoading: isLoading,
                hasError: state is OtpFailureState,
              ),
              const SizedBox(height: 28),
              OtpActions(email: email ?? '', isLoading: isLoading),
            ],
          ),
        );
      },
    );
  }
}
