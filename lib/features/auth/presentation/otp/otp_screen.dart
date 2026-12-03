import 'package:hetta/features/auth/presentation/otp/widgets/otp_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_cubit.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_resend_cubit.dart';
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
    child: OtpView(email: email),
  );
}
