import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/admin/domain/entities/delivery_pricing.dart';
import 'package:hetta/features/admin/domain/entities/wallet_settings.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/delivery_pricing_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/wallet_settings_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/wallet_settings_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The riders' wallet rules: the debt that stops new orders, how often
/// they withdraw, and Hetta's cut (set in the delivery pricing); tap to
/// edit the first two.
class WalletSettingsCard extends StatelessWidget {
  const WalletSettingsCard({super.key});

  Future<void> _edit(BuildContext context, WalletSettings current) async {
    final WalletSettingsCubit cubit = context.read<WalletSettingsCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WalletSettings? next = await WalletSettingsSheet.show(
      context,
      current,
    );
    if (next == null) return;
    final Failure? failure = await cubit.save(next);
    if (!context.mounted) return;
    if (failure == null) {
      AppSnackBar.success(context, l10n.adminWalletSaved);
    } else {
      AppSnackBar.error(context, failureMessage(l10n, failure));
    }
  }

  List<String> _lines(
    AppLocalizations l10n,
    String lang,
    WalletSettings settings,
    DeliveryPricing? pricing,
  ) => [
    l10n.adminWalletLimitLine(
      Formatters.formatPiasters(-settings.minBalanceInPiasters, lang),
    ),
    if (settings.withdrawalDays == 0)
      l10n.adminWalletAnyTime
    else
      l10n.adminWalletEvery(settings.withdrawalDays),
    if (pricing != null)
      l10n.adminWalletCommission(
        '${100 - pricing.riderSharePercent}',
        Formatters.plainNumber(pricing.appFeePercent),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final WalletSettings? settings = switch (context
        .watch<WalletSettingsCubit>()
        .state) {
      Loaded(:final data) => data,
      _ => null,
    };
    final DeliveryPricing? pricing = switch (context
        .watch<DeliveryPricingCubit>()
        .state) {
      Loaded(:final data) => data,
      _ => null,
    };
    final TextStyle muted = AppTextStyles.caption.copyWith(
      color: AppColors.ink500,
    );
    return AppSurfaceCard(
      onTap: settings == null ? null : () => _edit(context, settings),
      child: Row(
        children: [
          Icon(AppIcons.wallet, color: AppColors.ink900),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.adminWalletTitle, style: AppTextStyles.title),
                if (settings == null)
                  Text(l10n.adminWalletHint, style: muted)
                else
                  for (final String line in _lines(
                    l10n,
                    lang,
                    settings,
                    pricing,
                  ))
                    Text(line, style: muted),
              ],
            ),
          ),
          Icon(AppIcons.edit, color: AppColors.ink500),
        ],
      ),
    );
  }
}
