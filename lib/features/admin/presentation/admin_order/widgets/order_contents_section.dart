import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_image_viewer.dart';
import 'package:hetta/core/widgets/app_item_note.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_file_section.dart';
import 'package:hetta/shared/domain/entities/staff_order_item.dart';
import 'package:material_ui/material_ui.dart';

/// What the customer asked for: the menu items with their notes, or the
/// text of an "order anything" request, and the rider's pickup photo.
class OrderContentsSection extends StatelessWidget {
  const OrderContentsSection({super.key, required this.file});

  final OrderFile file;

  String _kind(AppLocalizations l10n) => switch (file.requestKind) {
    'restaurant' => l10n.requestKindRestaurant,
    'market' => l10n.requestKindMarket,
    'parcel' => l10n.requestKindParcel,
    _ => l10n.requestKindOther,
  };

  Widget _item(StaffOrderItem item, String lang) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${item.quantity}×', style: AppTextStyles.price),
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
        Text(
          Formatters.formatPiasters(item.unitInPiasters * item.quantity, lang),
          style: AppTextStyles.body,
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final String? photo = file.pickupPhotoUrl;
    return OrderFileSection(
      icon: AppIcons.bag,
      title: l10n.adminOrderContents,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (file.isRequest) ...[
            Text(
              _kind(l10n),
              style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
            ),
            Text(file.requestText, style: AppTextStyles.body),
            const SizedBox(height: 8),
          ],
          for (final StaffOrderItem item in file.items) _item(item, lang),
          if (!file.isRequest && file.items.isEmpty)
            Text(l10n.adminOrderNoItems, style: AppTextStyles.caption),
          if (photo != null) ...[
            const SizedBox(height: 4),
            Text(l10n.pickupPhotoTitle, style: AppTextStyles.caption),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () => AppImageViewer.show(context, images: [photo]),
              child: AppNetworkImage(
                source: photo,
                width: 140,
                height: 100,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
