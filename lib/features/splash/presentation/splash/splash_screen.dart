import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_gradients.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:material_ui/material_ui.dart';

const String _skyline = 'assets/images/onboarding/Alexandria_patterns.webp';

/// The first screen: the logo pops in, the wordmark and tagline follow, then
/// the router sends the user to onboarding, login or home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Duration _visibleFor = Duration(milliseconds: 2400);

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(_visibleFor, () {
      // The redirect in the router decides where this really goes.
      if (mounted) context.goNamed(RouteNames.home);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppGradients.primaryVertical),
        child: Stack(
          children: [
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child:
                  const Image(
                        image: AssetImage(_skyline),
                        fit: BoxFit.fitWidth,
                        alignment: Alignment.bottomCenter,
                      )
                      .animate()
                      .fadeIn(duration: 900.ms, delay: 300.ms)
                      .slideY(begin: 0.15, end: 0, duration: 900.ms),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const HettaLogo(width: 150)
                      .animate()
                      .scale(
                        begin: const Offset(0.5, 0.5),
                        end: const Offset(1, 1),
                        duration: 700.ms,
                        curve: Curves.easeOutBack,
                      )
                      .fadeIn(duration: 500.ms),
                  const SizedBox(height: 20),
                  Text(
                        l10n.appName,
                        style: AppTextStyles.title.copyWith(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 4,
                          color: AppColors.onPrimary,
                        ),
                      )
                      .animate(delay: 500.ms)
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: 0.4, end: 0, curve: Curves.easeOutCubic),
                  const SizedBox(height: 8),
                  Text(
                    l10n.onboardingTagline,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ).animate(delay: 900.ms).fadeIn(duration: 500.ms),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
