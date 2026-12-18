import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/accounts/presentation/credit/cubit/credit_cubit.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// "Pay with your Hetta credit": shown only when the customer has some.
/// The server takes what the credit covers when the order is placed.
class CreditToggleCard extends StatelessWidget {
  const CreditToggleCard({super.key, required this.useCredit});

  final bool useCredit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;
    final int credit = context.select<CreditCubit, int>(
      (cubit) => switch (cubit.state) {
        Loaded<int>(:final data) => data,
        _ => 0,
      },
    );
    if (credit <= 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppSurfaceCard(
        selected: useCredit,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          value: useCredit,
          onChanged: context.read<CheckoutCubit>().setUseCredit,
          secondary: const Icon(AppIcons.credit, color: AppColors.success),
          title: Text(
            l10n.creditUseTitle,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            l10n.creditAvailable(Formatters.formatPiasters(credit, language)),
            style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
          ),
        ),
      ),
    );
  }
}
