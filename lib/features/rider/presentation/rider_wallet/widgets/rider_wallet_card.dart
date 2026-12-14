import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/rider_wallet_view.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's money today and what they owe, with their statement. Reads
/// the [RiderWalletCubit] the page provides.
class RiderWalletCard extends StatelessWidget {
  const RiderWalletCard({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RiderWalletCubit, LoadState<RiderWalletData>>(
        builder: (context, state) => AppLoadStateView<RiderWalletData>(
          state: state,
          loading: const SkeletonBox(
            height: 220,
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
          onRetry: context.read<RiderWalletCubit>().load,
          builder: (data) => RiderWalletView(data: data),
        ),
      );
}
