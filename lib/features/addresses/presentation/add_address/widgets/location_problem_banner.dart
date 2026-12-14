import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_state.dart';
import 'package:material_ui/material_ui.dart';

/// Tells the user why the device location is not available and what to do,
/// without blocking the map: they can still search or drag the pin.
class LocationProblemBanner extends StatelessWidget {
  const LocationProblemBanner({super.key});

  String _message(AppLocalizations l10n, LocationProblem problem) =>
      switch (problem) {
        LocationProblem.serviceDisabled => l10n.locationServiceOff,
        LocationProblem.denied => l10n.locationDenied,
        LocationProblem.deniedForever => l10n.locationDeniedForever,
        LocationProblem.unavailable => l10n.locationUnavailable,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<AddAddressCubit, AddAddressState>(
      buildWhen: (a, b) => a.locationFailure != b.locationFailure,
      builder: (context, state) {
        final LocationFailure? failure = state.locationFailure;
        if (failure == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Material(
            color: AppColors.surfaceCream,
            elevation: 3,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(AppIcons.locationOff, color: AppColors.error),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _message(l10n, failure.problem),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
