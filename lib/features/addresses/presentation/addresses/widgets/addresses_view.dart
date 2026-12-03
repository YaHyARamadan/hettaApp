import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_illustrations.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_hero_banner.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_cubit.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/address_actions_sheet.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_state.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/add_address_button.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/address_list.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/addresses_skeleton.dart';
import 'package:material_ui/material_ui.dart';

const String _heroAsset = AppIllustrations.mapMascot;

class AddressesView extends StatelessWidget {
  const AddressesView({super.key});

  Future<void> _manage(BuildContext context, Address address) async {
    final AddressesCubit cubit = context.read<AddressesCubit>();
    final String languageCode = Localizations.localeOf(context).languageCode;
    final AddressAction? action = await AddressActionsSheet.show(
      context,
      address,
    );
    switch (action) {
      case AddressAction.makeDefault:
        await cubit.makeDefault(address, languageCode);
      case AddressAction.delete:
        await cubit.remove(address, languageCode);
      case null:
        break;
    }
  }

  Future<void> _addAddress(BuildContext context) async {
    final AddressesCubit cubit = context.read<AddressesCubit>();
    final String languageCode = Localizations.localeOf(context).languageCode;
    final Object? added = await context.pushNamed(RouteNames.addAddress);
    // A saved address shows up in the list.
    if (added == true) await cubit.load(languageCode);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: BlocBuilder<AddressesCubit, AddressesState>(
          builder: (BuildContext context, AddressesState state) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              AppBackHeader(title: l10n.addressesTitle),
              AppHeroBanner(
                title: l10n.addressesHeroTitle,
                subtitle: l10n.addressesHeroSubtitle,
                imageAsset: _heroAsset,
              ),
              const SizedBox(height: 16),
              switch (state) {
                AddressesLoading() => const AddressesSkeleton(),
                AddressesError(:final failure) => AppErrorView(
                  failure: failure,
                  onRetry: () => context.read<AddressesCubit>().load(
                    Localizations.localeOf(context).languageCode,
                  ),
                ),
                AddressesLoaded(:final addresses) when addresses.isEmpty =>
                  AppEmptyView(
                    icon: AppIcons.locationOff,
                    message: l10n.addressesEmpty,
                  ),
                AddressesLoaded(:final addresses) => AddressList(
                  addresses: addresses,
                  onAddressTap: (address) => _manage(context, address),
                  confirmDelete: (address) => AppConfirmDialog.show(
                    context,
                    title: AppLocalizations.of(context).addressDeleteTitle,
                    message: AppLocalizations.of(context)
                        .addressDeleteMessage(address.label),
                    confirmLabel: AppLocalizations.of(context).addressDelete,
                    destructive: true,
                  ),
                  onAddressDelete: (address) =>
                      context.read<AddressesCubit>().remove(
                        address,
                        Localizations.localeOf(context).languageCode,
                      ),
                ),
              },
              if (state is AddressesLoaded) ...[
                const SizedBox(height: 24),
                AddAddressButton(onPressed: () => _addAddress(context)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
