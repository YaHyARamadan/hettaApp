import 'package:hetta/features/auth/presentation/otp/widgets/otp_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_cubit.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_resend_cubit.dart';
import 'package:material_ui/material_ui.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key, this.email});

  final String? email;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<OtpCubit>(create: (_) => OtpCubit()),
      BlocProvider<OtpResendCubit>(
        create: (_) => OtpResendCubit()..startCooldown(),
      ),
    ],
    child: OtpView(email: email),
  );
}
