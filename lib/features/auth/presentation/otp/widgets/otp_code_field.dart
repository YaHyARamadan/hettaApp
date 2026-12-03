import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/config/app_config.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinput/pinput.dart';

/// The width of the pin row and the buttons under it.
const double otpContentWidth = 256;

/// The code field (four digits on mocks, six on Supabase). It's always laid out left to right, since a
/// code reads that way even in Arabic.
class OtpCodeField extends StatelessWidget {
  const OtpCodeField({
    super.key,
    required this.isLoading,
    required this.hasError,
  });

  final bool isLoading;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    // Supabase sends at least six digits; the mock backend uses four.
    final int length = AppConfig.useSupabase ? 6 : 4;
    final double pinWidth = length == 4 ? 58 : 36;
    final PinTheme pinTheme = PinTheme(
      width: pinWidth,
      height: 58,
      textStyle: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.onPrimary,
      ),
      decoration: const BoxDecoration(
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
    return SizedBox(
      width: otpContentWidth,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Pinput(
          key: const ValueKey<String>('otp-input'),
          length: length,
          autofocus: true,
          enabled: !isLoading,
          keyboardType: TextInputType.number,
          onChanged: context.read<OtpCubit>().codeChanged,
          separatorBuilder: (int index) => const SizedBox(width: 8),
          defaultPinTheme: pinTheme,
          focusedPinTheme: focusedPinTheme,
          submittedPinTheme: focusedPinTheme,
          errorText: hasError ? AppLocalizations.of(context).otpInvalid : null,
          forceErrorState: hasError,
        ),
      ),
    );
  }
}
