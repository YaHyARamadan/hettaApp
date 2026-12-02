import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_underline.dart';
import 'package:material_ui/material_ui.dart';

/// The first onboarding page: the logo, the wordmark under it, the tagline.
class OnboardingBrandPage extends StatelessWidget {
  const OnboardingBrandPage({
    super.key,
    required this.wordmark,
    required this.tagline,
  });

  final String wordmark;
  final String tagline;

  /// The logo's viewBox is 897x724.
  static const double _logoAspectRatio = 897 / 724;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Flexible, so the logo is what gives way on a short screen.
                Flexible(
                  child: Transform.translate(
                    // The SVG includes asymmetric decorative marks on its
                    // right side, so its mathematical center looks too far
                    // left. Nudge only the artwork, not the wordmark below.
                    offset: Offset(constraints.maxWidth * 0.03, 0),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.58,
                      ),
                      child: AspectRatio(
                        aspectRatio: _logoAspectRatio,
                        // Decorative: the wordmark below already names the app.
                        child: ExcludeSemantics(child: const HettaLogo()),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _Wordmark(wordmark),
                const SizedBox(height: 24),
                Text(
                  tagline,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.display.copyWith(
                    fontSize: 40,
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                const OnboardingUnderline(),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The wordmark set as text. It is fitted to a share of the width so it
/// keeps the mockup's proportion whatever the font metrics.
class _Wordmark extends StatelessWidget {
  const _Wordmark(this.text);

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
          style: AppTextStyles.wordmark.copyWith(color: AppColors.onPrimary),
        ),
      ),
    );
  }
}
