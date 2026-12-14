import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/reports/domain/usecases/reports_usecases.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Customer service: a one-time discount code for this customer; the
/// server makes the code and posts it in the thread.
class CompensateCodeSheet extends StatefulWidget {
  const CompensateCodeSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => BlocProvider.value(
      value: context.read<ReportThreadCubit>(),
      child: const CompensateCodeSheet(),
    ),
  );

  @override
  State<CompensateCodeSheet> createState() => _CompensateCodeSheetState();
}

class _CompensateCodeSheetState extends State<CompensateCodeSheet> {
  int _percent = SendDiscountCodeUseCase.percents[1];
  bool _sending = false;

  Future<void> _send() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _sending = true);
    final Failure? failure = await context.read<ReportThreadCubit>().sendCode(
      _percent,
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
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.compensateCode, style: AppTextStyles.title),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final int percent in SendDiscountCodeUseCase.percents)
                ChoiceChip(
                  label: Text(l10n.compensatePercent('$percent')),
                  selected: percent == _percent,
                  onSelected: (_) => setState(() => _percent = percent),
                ),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(
            label: l10n.compensateSendCode,
            isLoading: _sending,
            onPressed: _send,
          ),
        ],
      ),
    );
  }
}
