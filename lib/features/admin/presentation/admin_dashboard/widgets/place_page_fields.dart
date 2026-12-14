import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_field_group.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// What the place's page says: its description in both languages, its
/// hours, and the rating, bill for two and discount the admin sets.
class PlacePageFields extends StatelessWidget {
  const PlacePageFields({
    super.key,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.opensAt,
    required this.closesAt,
    required this.rating,
    required this.priceForTwo,
    required this.discount,
  });

  final TextEditingController descriptionEn;
  final TextEditingController descriptionAr;
  final TextEditingController opensAt;
  final TextEditingController closesAt;
  final TextEditingController rating;
  final TextEditingController priceForTwo;
  final TextEditingController discount;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (String label, TextEditingController controller) in [
          (l10n.adminDescriptionEn, descriptionEn),
          (l10n.adminDescriptionAr, descriptionAr),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: controller,
              minLines: 2,
              maxLines: 4,
              maxLength: 500,
              decoration: InputDecoration(labelText: label),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: l10n.storeOpensAt,
                hint: l10n.placeHoursHint,
                controller: opensAt,
                keyboardType: TextInputType.datetime,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                label: l10n.storeClosesAt,
                hint: l10n.placeHoursHint,
                controller: closesAt,
                keyboardType: TextInputType.datetime,
              ),
            ),
          ],
        ),
        AppFieldGroup(
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          fields: [
            (l10n.placeRatingField, rating),
            (l10n.placePriceForTwoField, priceForTwo),
            (l10n.placeDiscountField, discount),
          ],
        ),
      ],
    );
  }
}
