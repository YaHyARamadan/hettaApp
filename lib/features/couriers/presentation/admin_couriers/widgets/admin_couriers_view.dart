import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_filter_pill.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/reason_sheet.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/presentation/admin_couriers/cubit/admin_couriers_cubit.dart';
import 'package:hetta/features/couriers/presentation/admin_couriers/widgets/courier_application_sheet.dart';
import 'package:hetta/features/couriers/presentation/admin_couriers/widgets/courier_application_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The partner applications: those waiting (oldest first) or the decided
/// ones. Opening one shows its papers; approving makes the account a
/// rider, rejecting asks why.
class AdminCouriersView extends StatelessWidget {
  const AdminCouriersView({super.key});

  Future<void> _open(
    BuildContext context,
    CourierApplication application,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminCouriersCubit cubit = context.read<AdminCouriersCubit>();
    final bool? approve = await CourierApplicationSheet.show(
      context,
      application: application,
      link: cubit.paperLink,
    );
    if (approve == null || !context.mounted) return;
    String reason = '';
    if (approve) {
      final bool sure = await AppConfirmDialog.show(
        context,
        title: l10n.courierApproveTitle,
        message: l10n.courierApproveMessage(application.fullName),
        confirmLabel: l10n.courierApprove,
        icon: AppIcons.check,
      );
      if (!sure) return;
    } else {
      final String? why = await ReasonSheet.show(
        context,
        title: l10n.courierRejectTitle,
        message: l10n.courierRejectMessage,
        confirmLabel: l10n.courierReject,
      );
      if (why == null) return;
      reason = why;
    }
    final Failure? failure = await cubit.review(
      application,
      approve: approve,
      reason: reason,
    );
    if (!context.mounted) return;
    if (failure == null) {
      AppSnackBar.success(
        context,
        approve ? l10n.courierApprovedDone : l10n.courierRejectedDone,
      );
    } else {
      AppSnackBar.error(context, failureMessage(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminCouriersCubit cubit = context.read<AdminCouriersCubit>();
    return BlocBuilder<AdminCouriersCubit, LoadState<List<CourierApplication>>>(
      builder: (context, state) => RefreshIndicator(
        onRefresh: () => cubit.load(silent: true),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Row(
              children: [
                for (final (bool pending, String label) in [
                  (true, l10n.couriersWaiting),
                  (false, l10n.couriersDecided),
                ]) ...[
                  AppFilterPill(
                    label: label,
                    selected: cubit.showsPending == pending,
                    onTap: () => cubit.showPending(pending),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 12),
            AppLoadStateView<List<CourierApplication>>(
              state: state,
              loading: const SkeletonBox(height: 240),
              onRetry: cubit.load,
              isEmpty: (applications) => applications.isEmpty,
              empty: AppEmptyView(
                icon: AppIcons.partner,
                message: cubit.showsPending
                    ? l10n.couriersEmptyWaiting
                    : l10n.couriersEmptyDecided,
              ),
              builder: (applications) => Column(
                children: [
                  for (final CourierApplication application in applications)
                    CourierApplicationTile(
                      application: application,
                      onTap: () => _open(context, application),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
