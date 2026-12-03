import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/my_requests/cubit/my_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/my_requests/widgets/my_request_card.dart';
import 'package:material_ui/material_ui.dart';

class MyRequestsView extends StatelessWidget {
  const MyRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MyRequestsCubit cubit = context.read<MyRequestsCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(RouteNames.newRequest),
        icon: const Icon(AppIcons.add),
        label: Text(l10n.requestTitle),
      ),
      body: AppGradientBackground(
        child: Column(
          children: [
            AppBackHeader(title: l10n.requestsMine),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => cubit.load(silent: true),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    BlocBuilder<
                      MyRequestsCubit,
                      LoadState<List<CustomRequest>>
                    >(
                      builder: (context, state) =>
                          AppLoadStateView<List<CustomRequest>>(
                            state: state,
                            loading: const SkeletonBox(height: 160),
                            onRetry: cubit.load,
                            isEmpty: (items) => items.isEmpty,
                            empty: AppEmptyView(
                              icon: Icons.shopping_bag_outlined,
                              message: l10n.requestsEmpty,
                            ),
                            builder: (items) => Column(
                              children: [
                                for (final CustomRequest request in items)
                                  MyRequestCard(request: request),
                              ],
                            ),
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
