import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/cubit/onboarding_cubit.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_page_indicator.dart';
import 'package:material_ui/material_ui.dart';

/// The page dots and the "Next" / "Get started" button.
class OnboardingBottomBar extends StatelessWidget {
  const OnboardingBottomBar({
    super.key,
    required this.pageCount,
    required this.onNext,
    required this.onComplete,
  });

  final int pageCount;
  final VoidCallback onNext;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // The mockup gives the button generous side margins.
    final double sideMargin = (MediaQuery.sizeOf(context).width * 0.15).clamp(
      24.0,
      72.0,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(sideMargin, 12, sideMargin, 24),
      child: BlocBuilder<OnboardingCubit, OnboardingState>(
        buildWhen: (previous, current) =>
            previous.pageIndex != current.pageIndex,
        builder: (BuildContext context, OnboardingState state) {
          final bool isLastPage = state.pageIndex == pageCount - 1;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OnboardingPageIndicator(
                pageCount: pageCount,
                currentIndex: state.pageIndex,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: isLastPage
                      ? l10n.onboardingGetStarted
                      : l10n.onboardingNext,
                  onPressed: isLastPage ? onComplete : onNext,
                  trailingIcon: AppIcons.arrowForward,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
