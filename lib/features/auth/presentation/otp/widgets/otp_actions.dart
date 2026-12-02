import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_cubit.dart';
import 'package:hetta/features/auth/presentation/otp/widgets/otp_code_field.dart';
import 'package:hetta/features/auth/presentation/otp/widgets/resend_otp_button.dart';
import 'package:material_ui/material_ui.dart';

/// The verify button and "resend code" under the pin.
class OtpActions extends StatelessWidget {
  const OtpActions({super.key, required this.email, required this.isLoading});

  final String email;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        width: otpContentWidth,
        child: AppButton(
          label: AppLocalizations.of(context).otpButton,
          onPressed: () {
            FocusScope.of(context).unfocus();
            context.read<OtpCubit>().verify(email: email);
          },
          isLoading: isLoading,
          trailingIcon: AppIcons.arrowForward,
        ),
      ),
      const SizedBox(height: 8),
      ResendOtpButton(email: email, disabled: isLoading),
    ],
  );
}
