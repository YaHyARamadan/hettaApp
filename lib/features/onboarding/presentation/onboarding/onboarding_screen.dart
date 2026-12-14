import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/cubit/onboarding_cubit.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_view.dart';
import 'package:material_ui/material_ui.dart';

/// The three onboarding pages, shown until the user finishes or skips them.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<OnboardingCubit>(
    create: (BuildContext context) => getIt<OnboardingCubit>(),
    child: const OnboardingView(),
  );
}
