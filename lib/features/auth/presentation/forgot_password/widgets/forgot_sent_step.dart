import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_state.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_heading.dart';
import 'package:material_ui/material_ui.dart';

/// Step two: the link is on its way; open it on this phone.
class ForgotSentStep extends StatelessWidget {
  const ForgotSentStep({super.key, required this.state});

  final ForgotPasswordState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        AuthHeading(
          title: l10n.forgotSentTitle,
          subtitle: l10n.forgotSentSubtitle(state.email),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: context.read<ForgotPasswordCubit>().changeEmail,
          child: Text(l10n.forgotChangeEmail),
        ),
      ],
    );
  }
}
