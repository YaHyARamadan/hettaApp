import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/add_address_view.dart';
import 'package:material_ui/material_ui.dart';

/// Pick a delivery address on the map: search, use the device location or
/// drag the map under the pin, then save.
class AddAddressScreen extends StatelessWidget {
  const AddAddressScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<AddAddressCubit>(
    create: (context) => getIt<AddAddressCubit>(),
    child: const AddAddressView(),
  );
}
