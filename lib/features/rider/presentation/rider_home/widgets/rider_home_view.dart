import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_role_background.dart';
import 'package:hetta/core/widgets/app_staff_header.dart';
import 'package:hetta/features/requests/presentation/open_requests/widgets/open_requests_section.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/rider_available_section.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/rider_online_card.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/rider_today_card.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/rider_wallet_alert.dart';
import 'package:hetta/features/rider/presentation/rider_shell/cubit/rider_online_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_shell/cubit/rider_online_state.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_note.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_section_title.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's Home on the night road: the online switch, today at a
/// glance, then (online) one list of everything to take: orders and
/// "order anything" requests together, newest first, each with its kind.
/// No shopping pages.
class RiderHomeView extends StatefulWidget {
  const RiderHomeView({super.key});

  @override
  State<RiderHomeView> createState() => _RiderHomeViewState();
}

class _RiderHomeViewState extends State<RiderHomeView> {
  /// Bumped by pull to refresh, so the requests read again too.
  int _refreshes = 0;

  Future<void> _refresh() async {
    setState(() => _refreshes++);
    await Future.wait([
      context.read<RiderOrdersCubit>().load(silent: true),
      context.read<RiderOnlineCubit>().load(),
      context.read<RiderWalletCubit>().load(silent: true),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.page,
      body: AppRoleBackground(
        child: Column(
          children: [
            AppStaffHeader(title: l10n.riderDashboard),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: BlocBuilder<RiderOnlineCubit, RiderOnlineState>(
                  builder: (context, online) => ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      const RiderWalletAlert(),
                      const RiderOnlineCard(),
                      const SizedBox(height: 12),
                      const RiderTodayCard(),
                      if (online.online) ...[
                        RiderSectionTitle(title: l10n.riderAvailableNow),
                        OpenRequestsScope(
                          refreshSignal: _refreshes,
                          child: const RiderAvailableSection(),
                        ),
                      ] else if (online.known) ...[
                        const SizedBox(height: 16),
                        RiderNote(
                          icon: AppIcons.online,
                          text: l10n.riderOfflineNote,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
