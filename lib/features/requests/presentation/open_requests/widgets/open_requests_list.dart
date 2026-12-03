import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/open_requests/cubit/open_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/open_requests/widgets/open_request_card.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's "Requests" tab.
class OpenRequestsList extends StatelessWidget {
  const OpenRequestsList({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<OpenRequestsCubit>()..load(),
    child: Builder(
      builder: (context) {
        final OpenRequestsCubit cubit = context.read<OpenRequestsCubit>();
        return RefreshIndicator(
          onRefresh: () => cubit.load(silent: true),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              BlocBuilder<OpenRequestsCubit, LoadState<List<CustomRequest>>>(
                builder: (context, state) =>
                    AppLoadStateView<List<CustomRequest>>(
                      state: state,
                      loading: const SkeletonBox(height: 160),
                      onRetry: cubit.load,
                      isEmpty: (items) => items.isEmpty,
                      empty: AppEmptyView(
                        icon: Icons.shopping_bag_outlined,
                        message: AppLocalizations.of(context).requestsNoneOpen,
                      ),
                      builder: (items) => Column(
                        children: [
                          for (final CustomRequest request in items)
                            OpenRequestCard(request: request),
                        ],
                      ),
                    ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
