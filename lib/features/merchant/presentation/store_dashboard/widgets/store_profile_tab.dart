import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/store_profile_cubit.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/widgets/store_profile_form.dart';
import 'package:hetta/features/places/places.dart';
import 'package:material_ui/material_ui.dart';

/// The owner edits the store: names, description, contact, location, hours
/// and whether it takes orders now.
class StoreProfileTab extends StatelessWidget {
  const StoreProfileTab({super.key, required this.storeId});

  final String storeId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<StoreProfileCubit>(param1: storeId)..load(),
    child: BlocBuilder<StoreProfileCubit, LoadState<PartnerPlace>>(
      builder: (context, state) => AppLoadStateView<PartnerPlace>(
        state: state,
        loading: const SkeletonBox(height: 300),
        onRetry: context.read<StoreProfileCubit>().load,
        builder: (store) => StoreProfileForm(store: store),
      ),
    ),
  );
}
