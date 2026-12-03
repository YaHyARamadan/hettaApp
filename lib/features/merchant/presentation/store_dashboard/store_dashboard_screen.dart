import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/my_stores_cubit.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/widgets/no_store_view.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/widgets/store_dashboard_view.dart';
import 'package:material_ui/material_ui.dart';

/// Loads the stores the user works at and opens the first one.
class StoreDashboardScreen extends StatelessWidget {
  const StoreDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<MyStoresCubit>()..load(),
    child: BlocBuilder<MyStoresCubit, LoadState<List<MyStore>>>(
      builder: (context, state) => AppLoadStateView<List<MyStore>>(
        state: state,
        loading: const Scaffold(
          body: AppGradientBackground(
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
        onRetry: context.read<MyStoresCubit>().load,
        isEmpty: (stores) => stores.isEmpty,
        empty: const NoStoreView(),
        builder: (stores) => StoreDashboardView(store: stores.first),
      ),
    ),
  );
}
