import 'package:hetta/features/home/presentation/home/widgets/home_scroll.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_cubit.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_state.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_backdrop.dart';
import 'package:material_ui/material_ui.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => HomeViewState();
}

class HomeViewState extends State<HomeView> {
  String? _languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String languageCode = Localizations.localeOf(context).languageCode;
    if (_languageCode == languageCode) return;
    _languageCode = languageCode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeCubit>().loadHome(languageCode);
    });
  }

  Future<void> _refresh() => context.read<HomeCubit>().refresh(
    _languageCode ?? Localizations.localeOf(context).languageCode,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocListener<HomeCubit, HomeState>(
      listenWhen: (HomeState previous, HomeState current) =>
          current is HomeLoaded &&
          current.refreshFailure != null &&
          (previous is! HomeLoaded ||
              previous.refreshFailure != current.refreshFailure),
      listener: (BuildContext context, HomeState state) {
        if (state case HomeLoaded(:final refreshFailure?)) {
          AppSnackBar.error(context, failureMessage(l10n, refreshFailure));
        }
      },
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (BuildContext context, HomeState state) =>
            AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: AppColors.isDark
                    ? Brightness.light
                    : Brightness.dark,
                statusBarBrightness: AppColors.isDark
                    ? Brightness.dark
                    : Brightness.light,
              ),
              child: Scaffold(
                backgroundColor: Colors.transparent,
                extendBodyBehindAppBar: true,
                body: HomeBackdrop(
                  child: SafeArea(
                    top: false,
                    child: RefreshIndicator(
                      color: AppColors.ink900,
                      backgroundColor: AppColors.surface,
                      onRefresh: _refresh,
                      child: HomeScroll(state: state),
                    ),
                  ),
                ),
              ),
            ),
      ),
    );
  }
}
