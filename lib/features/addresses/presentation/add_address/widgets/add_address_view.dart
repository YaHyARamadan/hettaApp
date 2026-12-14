import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_state.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/address_details_panel.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/address_map.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/location_problem_banner.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/locate_me_button.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/map_attribution.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/map_top_bar.dart';
import 'package:material_ui/material_ui.dart';

/// The map fills the screen; the search, the locate button and the address
/// panel float over it.
class AddAddressView extends StatelessWidget {
  const AddAddressView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: BlocListener<AddAddressCubit, AddAddressState>(
          listenWhen: (a, b) => a.saved != b.saved || a.failure != b.failure,
          listener: (context, state) {
            if (state.saved != null) {
              AppSnackBar.success(context, l10n.addAddressSaved);
              // The new address id goes back to whoever opened this page.
              if (context.canPop()) context.pop(state.saved!.id);
            } else if (state.failure != null) {
              AppSnackBar.error(context, l10n.commonServerError);
            }
          },
          child: const Stack(
            children: [
              Positioned.fill(child: AddressMap()),
              SafeArea(
                child: Column(
                  children: [
                    MapTopBar(),
                    LocationProblemBanner(),
                    Spacer(),
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: 8,
                        end: 16,
                        bottom: 12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          MapAttribution(),
                          Spacer(),
                          LocateMeButton(),
                        ],
                      ),
                    ),
                    AddressDetailsPanel(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
