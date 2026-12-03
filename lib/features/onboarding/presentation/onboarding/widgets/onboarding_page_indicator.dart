import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_dot.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

const double _slotWidth = 24;
const double _dotSize = 8;
const Duration _slideDuration = Duration(milliseconds: 250);

/// The page dots above the button. A black pill marks the current page and
/// slides between the slots; the other pages are faint dots.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.pageCount,
    required this.currentIndex,
  });

  final int pageCount;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: pageCount * _slotWidth,
      height: _dotSize,
      child: Stack(
        children: [
          Row(
            children: [
              for (int i = 0; i < pageCount; i++)
                SizedBox(
                  width: _slotWidth,
                  child: Center(
                    child: OnboardingDot(
                      color: AppColors.onPrimary.withValues(alpha: 0.28),
                    ),
                  ),
                ),
            ],
          ),
          AnimatedAlign(
            duration: _slideDuration,
            curve: Curves.easeOutCubic,
            alignment: AlignmentDirectional(
              pageCount == 1 ? -1 : -1 + 2 * currentIndex / (pageCount - 1),
              0,
            ),
            child: const OnboardingDot(
              width: _slotWidth,
              color: AppColors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
