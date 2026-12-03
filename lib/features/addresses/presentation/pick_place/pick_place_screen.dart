import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:hetta/features/addresses/presentation/pick_place/widgets/pick_place_view.dart';
import 'package:material_ui/material_ui.dart';

/// Pick any place on the map (a shop, a pharmacy) and return it as a
/// `PickupPoint`. Reuses the address map, search and locate-me.
class PickPlaceScreen extends StatelessWidget {
  const PickPlaceScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<AddAddressCubit>(
    create: (context) => getIt<AddAddressCubit>(),
    child: const PickPlaceView(),
  );
}
