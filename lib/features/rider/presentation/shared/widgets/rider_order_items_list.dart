import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/shared/domain/entities/staff_order_item.dart';
import 'package:hetta/core/widgets/app_item_note.dart';
import 'package:material_ui/material_ui.dart';

/// What to buy: quantity, name, size and add-ons, and the line price.
class RiderOrderItemsList extends StatelessWidget {
  const RiderOrderItemsList({super.key, required this.items, this.limit});

  final List<StaffOrderItem> items;

  /// Shows only the first lines (on the card); null shows all.
  final int? limit;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    final List<StaffOrderItem> shown = limit == null
        ? items
        : items.take(limit!).toList();
    final int hidden = items.length - shown.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final StaffOrderItem item in shown)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${item.quantity}×',
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink900,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: AppTextStyles.body),
                      if (item.extras.isNotEmpty)
                        Text(
                          item.extras,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.ink500,
                          ),
                        ),
                      if (item.note.isNotEmpty) AppItemNote(note: item.note),
                    ],
                  ),
                ),
                if (item.unitInPiasters > 0)
                  Text(
                    Formatters.formatPiasters(
                      item.unitInPiasters * item.quantity,
                      lang,
                    ),
                    style: AppTextStyles.caption.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),
        if (hidden > 0)
          Text(
            '+$hidden',
            style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
          ),
      ],
    );
  }
}
