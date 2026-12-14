import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/language_switch_button.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/cubit/onboarding_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The language switch at the start edge and "Skip" at the end edge. On the last page it is hidden but keeps its
/// space, so nothing jumps.
class OnboardingSkipButton extends StatelessWidget {
  const OnboardingSkipButton({
    super.key,
    required this.pageCount,
    required this.onSkip,
  });

  final int pageCount;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 24, 4),
    child: Row(
      children: [
        const LanguageSwitchButton(),
        const Spacer(),
        BlocBuilder<OnboardingCubit, OnboardingState>(
          buildWhen: (previous, current) =>
              previous.pageIndex != current.pageIndex,
          builder: (BuildContext context, OnboardingState state) => Visibility(
            visible: state.pageIndex < pageCount - 1,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.ink500,
                textStyle: AppTextStyles.title,
              ),
              child: Text(AppLocalizations.of(context).onboardingSkip),
            ),
          ),
        ),
      ],
    ),
  );
}
