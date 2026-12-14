import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/cubit/onboarding_cubit.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_background.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_bottom_bar.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_pages.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/widgets/onboarding_skip_button.dart';
import 'package:material_ui/material_ui.dart';

/// A transparent status bar with dark icons, to sit on the light page.
const SystemUiOverlayStyle _statusBarStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark, // Android
  statusBarBrightness: Brightness.light, // iOS
);

/// The pager, its background and the skip and next controls.
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  static const int _pageCount = 3;
  static const Duration _pageAnimation = Duration(milliseconds: 350);

  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Marks the onboarding as seen, then leaves it.
  Future<void> _complete(BuildContext context) async {
    await context.read<OnboardingCubit>().complete();
    if (!context.mounted) return;
    context.goNamed(RouteNames.login);
  }

  void _showNextPage() => _pageController.nextPage(
    duration: _pageAnimation,
    curve: Curves.easeInOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _statusBarStyle,
        child: SafeArea(
          child: Stack(
            children: [
              const Positioned.fill(child: OnboardingBackground()),
              Column(
                children: [
                  OnboardingSkipButton(
                    pageCount: _pageCount,
                    onSkip: () => _complete(context),
                  ),
                  Expanded(
                    child: OnboardingPages(
                      controller: _pageController,
                      onPageChanged: (int index) =>
                          context.read<OnboardingCubit>().onPageChanged(index),
                    ),
                  ),
                  OnboardingBottomBar(
                    pageCount: _pageCount,
                    onNext: _showNextPage,
                    onComplete: () => _complete(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
