import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_state.dart';
import 'package:hetta/features/auth/presentation/forgot_password/widgets/forgot_email_step.dart';
import 'package:hetta/features/auth/presentation/forgot_password/widgets/forgot_sent_step.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
      listener: (context, state) =>
          AppSnackBar.error(context, switch (state.failure!) {
            NetworkFailure() => l10n.commonNetworkError,
            _ => l10n.commonServerError,
          }),
      builder: (context, state) => AuthScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AuthBackButton(onPressed: context.pop),
            const SizedBox(height: 24),
            switch (state.step) {
              ForgotPasswordStep.email => ForgotEmailStep(state: state),
              ForgotPasswordStep.sent => ForgotSentStep(state: state),
            },
          ],
        ),
      ),
    );
  }
}
