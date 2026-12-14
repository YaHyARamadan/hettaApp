import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/admin/domain/entities/withdrawal_request.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_finance_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/withdrawals_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/withdrawal_refuse_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// One rider waiting to be paid: who, how much, their wallet now, and
/// Approve (once paid; it leaves the wallet) or Refuse with a reason.
class WithdrawalTile extends StatelessWidget {
  const WithdrawalTile({super.key, required this.request});

  final WithdrawalRequest request;

  Future<void> _approve(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final WithdrawalsCubit cubit = context.read<WithdrawalsCubit>();
    final AdminFinanceCubit finance = context.read<AdminFinanceCubit>();
    final bool sure = await AppConfirmDialog.show(
      context,
      title: l10n.adminWithdrawalApproveTitle(
        Formatters.formatPiasters(request.amountInPiasters, lang),
      ),
      message: l10n.adminWithdrawalApproveBody(request.riderName),
      confirmLabel: l10n.adminWithdrawalApprove,
      icon: AppIcons.cash,
    );
    if (!sure) return;
    final Failure? failure = await cubit.decide(request, approve: true);
    if (failure == null) await finance.load(silent: true);
    if (context.mounted) _report(context, failure, l10n.adminWithdrawalDone);
  }

  Future<void> _refuse(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WithdrawalsCubit cubit = context.read<WithdrawalsCubit>();
    final String? note = await WithdrawalRefuseSheet.show(
      context,
      request.riderName,
    );
    if (note == null) return;
    final Failure? failure = await cubit.decide(
      request,
      approve: false,
      note: note,
    );
    if (context.mounted) {
      _report(context, failure, l10n.adminWithdrawalRefused);
    }
  }

  void _report(BuildContext context, Failure? failure, String done) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String message = failure?.message ?? '';
    if (failure == null) {
      AppSnackBar.success(context, done);
    } else if (failure is ValidationFailure ||
        message.contains('more than the balance') ||
        message.contains('no withdrawal is waiting')) {
      AppSnackBar.error(context, l10n.adminWithdrawalCannot);
    } else {
      AppSnackBar.error(context, failureMessage(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(int piasters) => Formatters.formatPiasters(piasters, lang);
    final bool fits = request.fitsBalance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.riderName,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    Formatters.formatDateTime(request.createdAt),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.ink700,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              money(request.amountInPiasters),
              style: AppTextStyles.title.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          fits
              ? l10n.adminWithdrawalBalance(money(request.balanceInPiasters))
              : l10n.adminWithdrawalOverBalance(
                  money(request.balanceInPiasters),
                ),
          style: AppTextStyles.caption.copyWith(
            color: fits ? AppColors.ink700 : AppColors.error,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            if (request.riderPhone.isNotEmpty)
              IconButton(
                tooltip: l10n.adminWithdrawalCall,
                onPressed: () => ExternalLinks.call(request.riderPhone),
                icon: const Icon(AppIcons.call),
              ),
            const Spacer(),
            TextButton(
              onPressed: () => _refuse(context),
              child: Text(l10n.adminWithdrawalRefuse),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: fits ? () => _approve(context) : null,
              child: Text(l10n.adminWithdrawalApprove),
            ),
          ],
        ),
      ],
    );
  }
}
