import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/features/splash/presentation/splash/widgets/splash_brand.dart';
import 'package:hetta/features/splash/presentation/splash/widgets/splash_progress.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen: the brand yellow (the same as the native splash, so
/// the hand-off is seamless), the logo and name arriving in the middle and
/// a short line filling at the bottom. Then the router takes over.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Duration _visibleFor = Duration(milliseconds: 1700);

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(_visibleFor, () {
      // The redirect in the router decides where this really goes.
      if (mounted) context.goNamed(RouteNames.home);
    });
  }

  @override
  Widget build(BuildContext context) => const AnnotatedRegion(
    value: SystemUiOverlayStyle.dark,
    child: Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Spacer(),
              SplashBrand(),
              Spacer(),
              SplashProgress(duration: _visibleFor),
              SizedBox(height: 48),
            ],
          ),
        ),
      ),
    ),
  );
}
