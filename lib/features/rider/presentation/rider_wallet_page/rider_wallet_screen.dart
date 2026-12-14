import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/app_role_background.dart';
import 'package:hetta/core/widgets/app_staff_header.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/cubit/rider_wallet_stats_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_wallet_page_body.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's Wallet tab: balance and withdrawals, a dashboard of their
/// money over 7, 30 or 90 days, and the latest transactions.
class RiderWalletScreen extends StatelessWidget {
  const RiderWalletScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<RiderWalletCubit>(
        create: (_) => getIt<RiderWalletCubit>()..load(),
      ),
      BlocProvider<RiderWalletStatsCubit>(
        create: (_) => getIt<RiderWalletStatsCubit>()..load(),
      ),
    ],
    child: Scaffold(
      backgroundColor: AppColors.page,
      body: AppRoleBackground(
        child: Column(
          children: [
            AppStaffHeader(title: AppLocalizations.of(context).riderWallet),
            const Expanded(child: RiderWalletPageBody()),
          ],
        ),
      ),
    ),
  );
}
