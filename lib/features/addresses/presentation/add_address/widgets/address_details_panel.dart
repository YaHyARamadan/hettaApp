import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_state.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/address_text_fields.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/address_type_selector.dart';
import 'package:material_ui/material_ui.dart';

/// The cream sheet at the bottom: the address under the pin, its type and
/// the save button.
class AddressDetailsPanel extends StatelessWidget {
  const AddressDetailsPanel({super.key});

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
          // Rises above the keyboard (the screen itself does not resize, so
          // the map stays still).
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: BlocBuilder<AddAddressCubit, AddAddressState>(
            builder: (context, state) {
              final AddAddressCubit cubit = context.read<AddAddressCubit>();
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.isResolving
                        ? l10n.addAddressResolving
                        : l10n.addAddressMoveMap,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.ink500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AddressTextFields(
                    street: state.street,
                    city: state.city,
                    onStreet: (value) => cubit.textEdited(street: value),
                    onCity: (value) => cubit.textEdited(city: value),
                  ),
                  const SizedBox(height: 12),
                  AddressTypeSelector(
                    selected: state.type,
                    onChanged: cubit.typeChanged,
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: l10n.addAddressSave,
                    isLoading: state.isSaving,
                    onPressed: state.canSave
                        ? () => cubit.save(_labelFor(l10n, state))
                        : null,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// "Home" and "Work" name themselves; any other address is named after its
  /// street.
  String _labelFor(AppLocalizations l10n, AddAddressState state) =>
      state.type == AddressType.other
      ? state.street.split(',').first.trim()
      : AddressTypeSelector.labelOf(l10n, state.type);
}
