import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The wordmark set as text. It is fitted to a share of the width so it
/// keeps the mockup's proportion whatever the font metrics.
class OnboardingWordmark extends StatelessWidget {
  const OnboardingWordmark(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.52,
      child: FittedBox(
        fit: BoxFit.fitWidth,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          textAlign: TextAlign.center,
          style: AppTextStyles.wordmark.copyWith(
            fontSize: 56,
            letterSpacing: 2,
            color: AppColors.ink900,
          ),
        ),
      ),
    );
  }
}
