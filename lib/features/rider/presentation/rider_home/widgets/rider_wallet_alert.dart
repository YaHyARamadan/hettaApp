import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/rider_wallet_line.dart';
import 'package:material_ui/material_ui.dart';

/// On Home, while the wallet is at the limit: why no orders come, and
/// what to do. Nothing otherwise.
class RiderWalletAlert extends StatelessWidget {
  const RiderWalletAlert({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocBuilder<RiderWalletCubit, LoadState<RiderWalletData>>(
      builder: (context, state) => switch (state) {
        Loaded(:final data) when data.wallet.blocked => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: RiderWalletLine(
            icon: AppIcons.warning,
            alert: true,
            text: l10n.walletBlockedNote(
              Formatters.formatPiasters(
                -data.wallet.minBalanceInPiasters,
                lang,
              ),
            ),
          ),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
