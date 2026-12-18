import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_role_background.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/reason_sheet.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/order_status_menu.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/staff_list_skeleton.dart';
import 'package:hetta/features/admin/presentation/admin_order/cubit/admin_order_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_file_body.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:material_ui/material_ui.dart';

/// The order page: the file, a status menu in the header and, while the
/// order is open, a button to cancel it with a reason.
class AdminOrderView extends StatelessWidget {
  const AdminOrderView({super.key});

  Future<void> _report(BuildContext context, Future<Failure?> action) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Failure? failure = await action;
    if (!context.mounted) return;
    if (failure == null) {
      AppSnackBar.success(context, l10n.adminOrderUpdated);
    } else {
      AppSnackBar.error(context, failureMessage(l10n, failure));
    }
  }

  Future<void> _cancel(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminOrderCubit cubit = context.read<AdminOrderCubit>();
    final String? reason = await ReasonSheet.show(
      context,
      title: l10n.adminOrderCancelTitle,
      message: l10n.adminOrderCancelMessage,
      confirmLabel: l10n.adminOrderCancel,
    );
    if (reason == null || !context.mounted) return;
    await _report(context, cubit.cancel(reason));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminOrderCubit cubit = context.read<AdminOrderCubit>();
    return BlocBuilder<AdminOrderCubit, LoadState<OrderFile>>(
      builder: (context, state) {
        final OrderFile? file = switch (state) {
          Loaded(:final data) => data,
          _ => null,
        };
        return Scaffold(
          backgroundColor: AppColors.adminSurface,
          bottomNavigationBar: file == null || !file.isOpen
              ? null
              : AppBottomActionBar(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      textStyle: AppTextStyles.title,
                      foregroundColor: AppColors.readableOn(
                        AppColors.surface,
                        AppColors.error,
                      ),
                    ),
                    onPressed: () => _cancel(context),
                    child: Text(l10n.adminOrderCancel),
                  ),
                ),
          body: AppRoleBackground(
            child: RefreshIndicator(
              onRefresh: () => cubit.load(silent: true),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                children: [
                  AppBackHeader(
                    title: l10n.orderDetailsOrderNumber(cubit.orderId),
                    trailing: file == null
                        ? null
                        : OrderStatusMenu(
                            current: file.status,
                            color: AppRoleStyle.of(context).headerForeground,
                            onSelected: (OrderStatus status) =>
                                _report(context, cubit.setStatus(status)),
                          ),
                  ),
                  AppLoadStateView<OrderFile>(
                    state: state,
                    loading: const StaffListSkeleton(),
                    onRetry: cubit.load,
                    builder: (file) => OrderFileBody(file: file),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
