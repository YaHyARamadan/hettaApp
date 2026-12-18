import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_summary_row.dart';
import 'package:hetta/features/accounts/presentation/credit/cubit/credit_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Under the totals when credit is used: what it covers and what is left
/// to pay, the same split place_order_v4 makes.
class CreditSummaryLines extends StatelessWidget {
  const CreditSummaryLines({super.key, required this.totalInPiasters});

  final int totalInPiasters;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;
    final int credit = context.select<CreditCubit, int>(
      (cubit) => switch (cubit.state) {
        Loaded<int>(:final data) => data,
        _ => 0,
      },
    );
    final int used = credit.clamp(0, totalInPiasters);
    if (used == 0) return const SizedBox.shrink();
    return Column(
      children: [
        const Divider(height: 20),
        AppSummaryRow(
          label: l10n.creditUsed,
          value: '- ${Formatters.formatPiasters(used, language)}',
        ),
        AppSummaryRow(
          label: l10n.creditLeftToPay,
          value: Formatters.formatPiasters(totalInPiasters - used, language),
          emphasized: true,
        ),
      ],
    );
  }
}
