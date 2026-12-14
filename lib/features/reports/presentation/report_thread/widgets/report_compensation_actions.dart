import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_state.dart';
import 'package:hetta/features/reports/presentation/report_thread/widgets/compensate_code_sheet.dart';
import 'package:hetta/features/reports/presentation/report_thread/widgets/compensate_credit_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Hetta credit and a discount code, each once per report: a button until
/// it is given, then what was given.
class ReportCompensationActions extends StatelessWidget {
  const ReportCompensationActions({super.key, required this.state});

  final ReportThreadState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;
    final bool busy = state.isCompensating;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (state.creditGivenInPiasters > 0)
          Chip(
            avatar: const Icon(AppIcons.checkCircle, size: 18),
            label: Text(
              l10n.compensateCreditDone(
                Formatters.formatPiasters(
                  state.creditGivenInPiasters,
                  language,
                ),
              ),
            ),
          )
        else
          OutlinedButton.icon(
            onPressed: busy ? null : () => CompensateCreditSheet.show(context),
            icon: const Icon(AppIcons.wallet),
            label: Text(l10n.compensateCredit),
          ),
        if (state.codeGiven.isNotEmpty)
          Chip(
            avatar: const Icon(AppIcons.checkCircle, size: 18),
            label: Text(l10n.compensateCodeDone(state.codeGiven)),
          )
        else
          OutlinedButton.icon(
            onPressed: busy ? null : () => CompensateCodeSheet.show(context),
            icon: const Icon(AppIcons.offer),
            label: Text(l10n.compensateCode),
          ),
      ],
    );
  }
}
