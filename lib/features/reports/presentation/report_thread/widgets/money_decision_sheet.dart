import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/reports/domain/entities/money_decision.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_cubit.dart';
import 'package:hetta/features/reports/presentation/report_thread/widgets/rider_action_picker.dart';
import 'package:material_ui/material_ui.dart';

/// The admin decides a money report: credit for the customer, the same
/// amount charged to the rider, and the rider's account. One server
/// transaction does it all and writes it to the audit log.
class MoneyDecisionSheet extends StatefulWidget {
  const MoneyDecisionSheet({super.key, required this.report});

  final Report report;

  static Future<void> show(BuildContext context, Report report) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => BlocProvider.value(
          value: context.read<ReportThreadCubit>(),
          child: MoneyDecisionSheet(report: report),
        ),
      );

  @override
  State<MoneyDecisionSheet> createState() => _MoneyDecisionSheetState();
}

class _MoneyDecisionSheetState extends State<MoneyDecisionSheet> {
  late final TextEditingController _refund = TextEditingController(
    text: widget.report.claimedInPiasters == null
        ? ''
        : '${widget.report.claimedInPiasters! / 100}'.replaceAll(
            RegExp(r'\.0$'),
            '',
          ),
  );
  final TextEditingController _note = TextEditingController();
  bool _chargeRider = true;
  RiderAction _action = RiderAction.suspend;

  @override
  void dispose() {
    _refund.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? refund = _refund.text.trim().isEmpty
        ? 0
        : Formatters.parseEgp(_refund.text);
    if (refund == null) {
      AppSnackBar.error(context, l10n.moneyReportInvalid);
      return;
    }
    final bool sure = await AppConfirmDialog.show(
      context,
      title: l10n.moneyDecisionConfirm,
      message: l10n.moneyDecisionWarning,
      confirmLabel: l10n.moneyDecisionConfirm,
      icon: AppIcons.decide,
      destructive: _action != RiderAction.none,
    );
    if (!sure || !mounted) return;
    final Failure? failure = await context.read<ReportThreadCubit>().decide(
      MoneyDecision(
        refundInPiasters: refund,
        chargeRider: _chargeRider && refund > 0,
        riderAction: _action,
        note: _note.text.trim(),
      ),
    );
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
      AppSnackBar.success(context, l10n.moneyDecisionDone);
    } else {
      AppSnackBar.error(
        context,
        failure is ValidationFailure
            ? l10n.moneyReportInvalid
            : failureMessage(l10n, failure),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool busy = context.select<ReportThreadCubit, bool>(
      (cubit) => cubit.state.isDeciding,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.moneyDecisionTitle, style: AppTextStyles.title),
            const SizedBox(height: 12),
            AppTextField(
              label: l10n.moneyDecisionRefund,
              hint: '0',
              controller: _refund,
              prefixIcon: AppIcons.credit,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _chargeRider,
              onChanged: (value) => setState(() => _chargeRider = value),
              title: Text(l10n.moneyDecisionCharge),
              subtitle: Text(
                l10n.moneyDecisionChargeHint,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.moneyDecisionAction,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            RiderActionPicker(
              value: _action,
              onChanged: (value) => setState(() => _action = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              minLines: 2,
              maxLines: 4,
              maxLength: 300,
              decoration: InputDecoration(hintText: l10n.moneyDecisionNote),
            ),
            AppButton(
              label: l10n.moneyDecisionConfirm,
              isLoading: busy,
              onPressed: _confirm,
            ),
          ],
        ),
      ),
    );
  }
}
