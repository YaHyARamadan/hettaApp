import 'package:hetta/features/addresses/presentation/addresses/widgets/addresses_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';

import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_cubit.dart';
import 'package:material_ui/material_ui.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key, this.cubit});

  /// Injected in tests; the app resolves the cubit from get_it.
  final AddressesCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final String languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider<AddressesCubit>(
      create: (_) => (cubit ?? getIt<AddressesCubit>())..load(languageCode),
      child: const AddressesView(),
    );
  }
}
