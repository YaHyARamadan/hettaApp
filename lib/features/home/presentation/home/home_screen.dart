import 'package:hetta/features/home/presentation/home/widgets/home_scroll.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_gradients.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_cubit.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_state.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.homeCubit});

  final HomeCubit? homeCubit;

  @override
  Widget build(BuildContext context) => homeCubit == null
      ? BlocProvider<HomeCubit>(
          create: (BuildContext context) => getIt<HomeCubit>(),
          child: const _HomeView(),
        )
      : BlocProvider<HomeCubit>.value(
          value: homeCubit!,
          child: const _HomeView(),
        );
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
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
              value: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
                statusBarBrightness: Brightness.light,
              ),
              child: Scaffold(
                backgroundColor: Colors.transparent,
                extendBodyBehindAppBar: true,
                body: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppGradients.primaryVertical,
                  ),
                  child: SafeArea(
                    top: false,
                    child: RefreshIndicator(
                      color: AppColors.onPrimary,
                      backgroundColor: AppColors.surfaceCream,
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
