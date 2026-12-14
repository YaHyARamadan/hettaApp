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
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/delivery_pricing_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/delivery_pricing_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The delivery pricing in force, with what 5 km costs; tap to edit.
class DeliveryPricingCard extends StatelessWidget {
  const DeliveryPricingCard({super.key});

  Future<void> _edit(BuildContext context, DeliveryPricing current) async {
    final DeliveryPricingCubit cubit = context.read<DeliveryPricingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DeliveryPricing? next = await DeliveryPricingSheet.show(
      context,
      current,
    );
    if (next == null) return;
    final Failure? failure = await cubit.save(next);
    if (!context.mounted) return;
    if (failure == null) {
      AppSnackBar.success(context, l10n.adminPricingSaved);
    } else {
      AppSnackBar.error(context, failureMessage(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocBuilder<DeliveryPricingCubit, LoadState<DeliveryPricing>>(
      builder: (context, state) {
        final DeliveryPricing? pricing = switch (state) {
          Loaded(:final data) => data,
          _ => null,
        };
        return AppSurfaceCard(
          onTap: pricing == null ? null : () => _edit(context, pricing),
          child: Row(
            children: [
              Icon(AppIcons.delivery, color: AppColors.ink900),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.adminPricingTitle, style: AppTextStyles.title),
                    Text(
                      pricing == null
                          ? l10n.adminPricingHint
                          : '${l10n.adminPricingPerKm}: '
                                '${Formatters.formatPiasters(pricing.perKmInPiasters, lang)}'
                                ' · ${l10n.adminPricingExample(Formatters.formatPiasters(pricing.customerFeeFor(5), lang))}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.ink500,
                      ),
                    ),
                    if (pricing != null)
                      Text(
                        l10n.adminPricingSplitLine(
                          Formatters.plainNumber(pricing.appFeePercent),
                          '${pricing.riderSharePercent}',
                        ),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.ink500,
                        ),
                      ),
                    if (pricing != null && pricing.adjustPercent != 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Chip(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: AppColors.primarySoft,
                          label: Text(
                            pricing.adjustPercent < 0
                                ? l10n.checkoutDeliveryOffer(
                                    '${-pricing.adjustPercent}',
                                  )
                                : l10n.adminPricingSurcharge(
                                    '${pricing.adjustPercent}',
                                  ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Icon(AppIcons.edit, color: AppColors.ink500),
            ],
          ),
        );
      },
    );
  }
}
