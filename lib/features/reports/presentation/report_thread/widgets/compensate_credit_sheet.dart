import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Customer service: how much Hetta credit to give, in pounds.
class CompensateCreditSheet extends StatefulWidget {
  const CompensateCreditSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => BlocProvider.value(
      value: context.read<ReportThreadCubit>(),
      child: const CompensateCreditSheet(),
    ),
  );

  @override
  State<CompensateCreditSheet> createState() => _CompensateCreditSheetState();
}

class _CompensateCreditSheetState extends State<CompensateCreditSheet> {
  final TextEditingController _amount = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _give() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int pounds = int.tryParse(_amount.text.trim()) ?? 0;
    setState(() => _sending = true);
    final Failure? failure = await context.read<ReportThreadCubit>().giveCredit(
      pounds * 100,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (failure == null) {
      Navigator.of(context).pop();
    } else {
      AppSnackBar.error(context, failureMessage(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.compensateCredit, style: AppTextStyles.title),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.compensateCreditHint,
            hint: '50',
            controller: _amount,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 8),
          AppButton(
            label: l10n.compensateGive,
            isLoading: _sending,
            onPressed: _give,
          ),
        ],
      ),
    );
  }
}
