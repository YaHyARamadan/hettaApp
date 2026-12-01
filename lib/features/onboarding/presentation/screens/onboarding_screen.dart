import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:hetta/features/onboarding/presentation/widgets/onboarding_background.dart';
import 'package:hetta/features/onboarding/presentation/widgets/onboarding_brand_page.dart';
import 'package:hetta/features/onboarding/presentation/widgets/onboarding_info_page.dart';
import 'package:hetta/features/onboarding/presentation/widgets/onboarding_page_indicator.dart';
import 'package:material_ui/material_ui.dart';

const String _deliveryIllustration =
    'assets/images/onboarding/onboarding_delivery.png';
const String _shoppingIllustration =
    'assets/images/onboarding/onboarding_shopping.webp';
const String _alexandriaPatterns =
    'assets/images/onboarding/Alexandria_patterns.webp';

/// A transparent status bar with dark icons, to sit on the yellow.
const SystemUiOverlayStyle _statusBarStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark, // Android
  statusBarBrightness: Brightness.light, // iOS
);

/// The three onboarding pages, shown until the user finishes or skips them.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OnboardingCubit>(
      create: (BuildContext context) => getIt<OnboardingCubit>(),
      child: const OnboardingView(),
    );
  }
}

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

  void _showNextPage() {
    _pageController.nextPage(
      duration: _pageAnimation,
      curve: Curves.easeInOutCubic,
    );
  }

  static bool _pageChanged(OnboardingState previous, OnboardingState current) =>
      previous.pageIndex != current.pageIndex;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _statusBarStyle,
        child: SafeArea(
          child: Stack(
            children: [
              const Positioned.fill(child: OnboardingBackground()),
              Column(
                children: [
                  _buildSkipRow(l10n),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (int index) =>
                          context.read<OnboardingCubit>().onPageChanged(index),
                      children: [
                        OnboardingBrandPage(
                          wordmark: l10n.appName,
                          tagline: l10n.onboardingTagline,
                        ),
                        OnboardingInfoPage(
                          illustration: _deliveryIllustration,
                          title: l10n.onboardingPage2Title,
                          subtitle: l10n.onboardingPage2Subtitle,
                          backgroundIllustration: _alexandriaPatterns,
                          backgroundOpacity: 0.5,
                          backgroundScale: 1.25,
                          illustrationScale: 1.0,
                        ),
                        OnboardingInfoPage(
                          illustration: _shoppingIllustration,
                          title: l10n.onboardingPage3Title,
                          subtitle: l10n.onboardingPage3Subtitle,
                        ),
                      ],
                    ),
                  ),
                  _buildBottomBar(l10n),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Skip sits at the end edge. On the last page it is hidden but keeps its
  /// space, so nothing jumps.
  Widget _buildSkipRow(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 24, 4),
      child: Align(
        alignment: AlignmentDirectional.topEnd,
        child: BlocBuilder<OnboardingCubit, OnboardingState>(
          buildWhen: _pageChanged,
          builder: (BuildContext context, OnboardingState state) => Visibility(
            visible: state.pageIndex < _pageCount - 1,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: TextButton(
              onPressed: () => _complete(context),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.onPrimary,
                textStyle: AppTextStyles.title,
              ),
              child: Text(l10n.onboardingSkip),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(AppLocalizations l10n) {
    // The mockup gives the button generous side margins.
    final double sideMargin = (MediaQuery.sizeOf(context).width * 0.15).clamp(
      24.0,
      72.0,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(sideMargin, 12, sideMargin, 24),
      child: BlocBuilder<OnboardingCubit, OnboardingState>(
        buildWhen: _pageChanged,
        builder: (BuildContext context, OnboardingState state) {
          final bool isLastPage = state.pageIndex == _pageCount - 1;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OnboardingPageIndicator(
                pageCount: _pageCount,
                currentIndex: state.pageIndex,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: isLastPage
                      ? l10n.onboardingGetStarted
                      : l10n.onboardingNext,
                  onPressed: isLastPage
                      ? () => _complete(context)
                      : _showNextPage,
                  trailingIcon: Icons.arrow_forward_rounded,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
