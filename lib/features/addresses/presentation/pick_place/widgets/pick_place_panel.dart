import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_state.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';
import 'package:material_ui/material_ui.dart';

/// The place under the pin and "Buy from here".
class PickPlacePanel extends StatelessWidget {
  const PickPlacePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.surfaceCream,
      elevation: 12,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: BlocBuilder<AddAddressCubit, AddAddressState>(
            builder: (context, state) {
              final String label = [
                state.street,
                state.city,
              ].where((part) => part.trim().isNotEmpty).join('، ');
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.pickPlaceHint,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.ink500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.isResolving
                        ? l10n.addAddressResolving
                        : (label.isEmpty ? '—' : label),
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => ExternalLinks.directions(
                      latitude: state.point.latitude,
                      longitude: state.point.longitude,
                    ),
                    icon: const Icon(AppIcons.route),
                    label: Text(l10n.placeRoute),
                  ),
                  const SizedBox(height: 8),
                  AppButton(
                    label: l10n.pickPlaceConfirm,
                    onPressed: state.isResolving
                        ? null
                        : () => context.pop(
                            PickupPoint(point: state.point, label: label),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
