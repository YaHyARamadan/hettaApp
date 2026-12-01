import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_hero_banner.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_cubit.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_state.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/add_address_button.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/address_list.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/addresses_skeleton.dart';
import 'package:material_ui/material_ui.dart';

const String _heroAsset = 'assets/images/login/login_mascot.png';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key, this.cubit});

  /// Injected in tests; the app resolves the cubit from get_it.
  final AddressesCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final String languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider<AddressesCubit>(
      create: (_) => (cubit ?? getIt<AddressesCubit>())..load(languageCode),
      child: const _AddressesView(),
    );
  }
}

class _AddressesView extends StatelessWidget {
  const _AddressesView();

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).comingSoon)),
      );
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
                  message: failureMessage(l10n, failure),
                  retryLabel: l10n.homeRetry,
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
                  onAddressTap: (_) => _showComingSoon(context),
                ),
              },
              if (state is AddressesLoaded) ...[
                const SizedBox(height: 24),
                AddAddressButton(onPressed: () => _showComingSoon(context)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
