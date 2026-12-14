import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/presentation/order_status_style.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:material_ui/material_ui.dart';

/// One line of the activity log: what happened, to which order, by whom.
/// On the order's own page the order number is left out ([showOrder]).
class ActivityTile extends StatelessWidget {
  const ActivityTile({super.key, required this.entry, this.showOrder = true});

  final ActivityEntry entry;
  final bool showOrder;

  String _what(AppLocalizations l10n, String lang) {
    String egp(String piasters) =>
        Formatters.formatPiasters(int.tryParse(piasters) ?? 0, lang);
    return switch (entry.kind) {
      'placed' => l10n.activityPlaced(egp(entry.detail)),
      'status' => l10n.activityStatus(
        (OrderStatus.values.asNameMap()[entry.detail] ?? OrderStatus.pending)
            .label(l10n),
      ),
      'claimed' => l10n.activityClaimed(entry.detail),
      'released' => l10n.activityReleased,
      'fee_proposed' => l10n.activityFeeProposed(egp(entry.detail)),
      'fee_accepted' => l10n.activityFeeAccepted,
      'fee_declined' => l10n.activityFeeDeclined,
      'admin_cancel' => l10n.activityAdminCancel(entry.detail),
      _ => entry.kind,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(AppIcons.history, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showOrder
                      ? '${l10n.orderDetailsOrderNumber(entry.orderId)} · '
                            '${_what(l10n, lang)}'
                      : _what(l10n, lang),
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  [
                    if (entry.actorName.isNotEmpty) entry.actorName,
                    Formatters.formatDateTime(entry.at),
                  ].join(' · '),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
