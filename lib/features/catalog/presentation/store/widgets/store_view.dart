import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/features/cart/presentation/widgets/view_cart_bar.dart';
import 'package:hetta/features/catalog/domain/entities/store_page.dart';
import 'package:hetta/features/catalog/presentation/category_products/widgets/category_products_skeleton.dart';
import 'package:hetta/features/catalog/presentation/store/cubit/store_cubit.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_page_body.dart';
import 'package:material_ui/material_ui.dart';

/// A restaurant's page; while it loads (or when it fails) a plain header
/// with the skeleton or the retry.
class StoreView extends StatelessWidget {
  const StoreView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    bottomNavigationBar: const ViewCartBar(),
    body: AppGradientBackground(
      child: BlocBuilder<StoreCubit, LoadState<StorePage>>(
        builder: (context, state) => switch (state) {
          Loaded<StorePage>(:final data) => StorePageBody(page: data),
          _ => ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              const AppBackHeader(title: ''),
              AppLoadStateView<StorePage>(
                state: state,
                loading: const CategoryProductsSkeleton(),
                onRetry: context.read<StoreCubit>().load,
                builder: (_) => const SizedBox.shrink(),
              ),
            ],
          ),
        },
      ),
    ),
  );
}
