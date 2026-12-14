import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/rider_home_view.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's Home tab. The orders and the online switch come from the
/// rider's shell; today's money is read here.
class RiderHomeScreen extends StatelessWidget {
  const RiderHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RiderWalletCubit>()..load(),
    child: const RiderHomeView(),
  );
}
