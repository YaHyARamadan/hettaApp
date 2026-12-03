import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_state.dart';
import 'package:material_ui/material_ui.dart';

/// A round button that jumps the map to the device location.
class LocateMeButton extends StatelessWidget {
  const LocateMeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final String tooltip = AppLocalizations.of(context).addAddressUseMyLocation;
    return BlocBuilder<AddAddressCubit, AddAddressState>(
      buildWhen: (a, b) => a.isLocating != b.isLocating,
      builder: (context, state) => AppPressable(
        child: Material(
          color: AppColors.primary,
          shape: const CircleBorder(),
          elevation: 4,
          child: IconButton(
            tooltip: tooltip,
            onPressed: state.isLocating
                ? null
                : () => context.read<AddAddressCubit>().locateMe(
                    Localizations.localeOf(context).languageCode,
                  ),
            icon: state.isLocating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.onSurface,
                    ),
                  )
                : const Icon(Icons.my_location_rounded),
            color: AppColors.onSurface,
          ),
        ),
      ),
    );
  }
}
