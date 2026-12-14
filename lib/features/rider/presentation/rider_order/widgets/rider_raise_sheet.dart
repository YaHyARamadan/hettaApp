import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_filter_pill.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// The rider picks how much more they want for [order] before taking it.
/// The customer then has a few minutes to accept; the order waits for
/// this rider meanwhile. Returns the raise in piasters, or null.
class RiderRaiseSheet extends StatefulWidget {
  const RiderRaiseSheet({super.key, required this.order});

  final StaffOrder order;

  static Future<int?> show(BuildContext context, StaffOrder order) =>
      showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        builder: (_) => RiderRaiseSheet(order: order),
      );

  @override
  State<RiderRaiseSheet> createState() => _RiderRaiseSheetState();
}

class _RiderRaiseSheetState extends State<RiderRaiseSheet> {
  int _raise = OfferPriceUseCase.choices.first;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(int v) => Formatters.formatPiasters(v, lang);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.riderRaiseTitle,
              style: AppTextStyles.title.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.riderRaiseHint,
              style: AppTextStyles.body.copyWith(color: AppColors.ink700),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final int raise in OfferPriceUseCase.choices)
                  AppFilterPill(
                    label: l10n.riderRaiseBy(money(raise)),
                    selected: raise == _raise,
                    onTap: () => setState(() => _raise = raise),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              l10n.riderRaiseNewTotal(
                money(widget.order.totalInPiasters + _raise),
              ),
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: l10n.riderRaiseSend,
              onPressed: () => Navigator.of(context).pop(_raise),
            ),
          ],
        ),
      ),
    );
  }
}
